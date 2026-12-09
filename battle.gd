extends Node2D
# Skybound battle. Data lives in stage_data.gd (sectors, enemies, waves) and
# cards.gd (power cards); this file runs the fight.
#
# Loop: waves of enemies arrive from the top; the pilot flies where you drag
# and fires straight up, or auto-aims when your finger is lifted; kills drop XP
# gems; collecting gems fills the run level and offers 3 cards; the base and its buildings
# help. Enemies that reach the force field hurt the shield, then the hull.
# Clear the last wave to win the stage.

const FIELD_W := 480.0
var FIELD_H := 800.0
var BASE_Y := 786.0
const DOME_RX := 300.0
const DOME_RY := 112.0
const PILOT_HEIGHT := 60.0
const P1_NAMES := ["fire_patch_0", "fire_patch_1", "fire_patch_2", "fire_patch_3", "bug_burning_0", "bug_burning_1", "bug_burning_2", "bug_burning_3",
	"arc_bolts_0", "arc_bolts_1", "arc_bolts_2", "arc_bolts_3", "ice_patch", "bug_chilled", "bug_frozen", "burst_ring", "beam_flare", "fire_trail", "beam", "flak_wall"]
var _p1 := {}          # name -> texture, only what has been delivered
# Luna s effects pack 2 (tools/cut_fx2.gd -> fx/pack2/): the same rule, every use guarded by _p2.has(..)
const P2_NAMES := ["aura_ring", "mark", "rod", "hunter", "armour_plate_0", "armour_plate_1", "armour_plate_2", "shield_bubble", "field", "lava_pool",
	"shot_bossgoo", "shot_poison", "shot_lava", "shot_rivet", "spore_pod", "lane", "runner_streak",
	"strike_scrap", "strike_eruption", "strike_shards", "strike_lightning", "strike_laser", "dome_shell", "coolant_mist"]
var _p2 := {}
var _drone_el := ""    # the drone body s own element: its bolts wear that colour, not the hero s
var _nova_k := 1.0     # how much wider the burst ring picture is than its ring
const FX_NAMES := ["sentry_tracer", "spark", "drone", "pop", "prism_burst", "bolt", "impact", "nova", "bolt_rail", "bolt_spark", "bolt_heavy", "bolt_twin"]
const SAVE := "user://skybound_save.json"

# ---- weapons ----
const WEAPONS := {
	# WEAPONS THAT PLAY DIFFERENTLY (2026-11-10, step 3 of DESIGN-base-and-helpers.md; texts in GearData.WEAPON_TEXT).
	# Energy, the all-rounder: every 5th bolt is a CHARGED SHOT (three times the damage)
	"laser_pistol": {"name": "Laser Pistol", "interval": 0.22, "speed": 520.0, "damage": 0.8, "projectiles": 1, "spread": 0.0, "hit_radius": 22.0, "charge": 5},
	# Scavenger set: two small bolts side by side (a bit more damage, some misses)
	"dual_minis": {"name": "Dual Minis", "interval": 0.22, "speed": 540.0, "damage": 0.52, "projectiles": 2, "spread": 0.07, "hit_radius": 18.0, "spark_every": 3},   # Electric: twin bolts, every 3rd ARCS to a second bug
	# Void set: a slow, heavy bolt (same damage per second, more per hit)
	"pulse_cannon": {"name": "Pulse Cannon", "interval": 0.6, "speed": 430.0, "damage": 2.6, "rate_per_level": 0.012, "projectiles": 1, "spread": 0.0, "hit_radius": 28.0, "big": true, "splash": 62.0},   # Void: slow shells that EXPLODE (the blast hits bugs around the one it struck)
	# Nightmare set: slow rail bolts that pierce every bug in their line
	"railgun": {"name": "Railgun", "interval": 0.45, "speed": 640.0, "damage": 1.5, "projectiles": 1, "spread": 0.0, "hit_radius": 20.0, "rail": true},
	# Solar set: fast, long-range bolts
	"laser_rifle": {"name": "Sun Rifle", "interval": 0.3, "speed": 620.0, "damage": 0.62, "projectiles": 3, "spread": 0.5, "hit_radius": 20.0, "range": 340.0},   # Fire: a FAN of three short-range bolts: fly close and it hits hardest
	# Frost set: rapid small bolts
	"frost_rifle": {"name": "Frost Rifle", "interval": 0.1, "speed": 620.0, "damage": 0.56, "rate_per_level": 0.015, "projectiles": 1, "spread": 0.0, "hit_radius": 20.0, "frost": true, "range": 420.0},   # Ice: a rapid stream that SLOWS what it hits; a little faster every level (2026-11-25: it fell behind against the late crowd, REVIEW-heroes-weapons.md)
}
var weapon_id := "laser_pistol"
var weapon_form := 1            # the weapon's shape (GearData.WEAPON_FORMS): II from Lv.10, III from Lv.20
var _mastery := {}              # Mastery.bonus for the class in hand
var _steps := {}                # WeaponSteps.bonus for the weapon in hand (its level milestones)
var _hud_left_n := -1          # the HUD's "n left" in this wave, and its text (rebuilt only when it changes)
var _hud_left := ""
var _volley_n := 0              # volleys fired this stage (a third shot every other one, the fan every 10th)
var _ice_patches: Array = []    # the cannon's Ice field: {pos, r, t} patches that slow bugs
var _shard_q: Array = []        # the pistol's Shatter: shards waiting to be added to the bullets
var _mastery_cls := "main"
var _mastery_pierce := 0        # every nth bolt pierces (rifle mastery 5)
var _shot_shape := "pellet"     # what the weapon in hand fires (Shots.shape by class): pellet / ball / stream / boulder
var _stream_fx := "slow"        # what the rifle's stream does, by the hero's element (Shots.stream_fx)
var _weapon_lv := 1             # the level of the weapon in hand (the cannon fires faster as it levels)
var _wpn := {}
var _wpn_id := ""              # what _wpn was built for (compared as is: no key string a call, night round 6)
var _wpn_form := -1
var _wpn_dirty := true          # set to force a rebuild (the level or the steps changed)

# the weapon in hand: its WEAPONS row with its form's changes laid over it (cached)
func _weapon() -> Dictionary:
	if _wpn_dirty or weapon_id != _wpn_id or weapon_form != _wpn_form:
		_wpn = Dictionary(WEAPONS[weapon_id]).duplicate()
		if _hk != "":   # the second six: HIS version of this class (HERO_WPN), then his shapes
			_wpn.merge(Dictionary(HERO_WPN[_hk].get(String(GearData.WEAPON_CLASS.get(weapon_id, "main")), {})), true)
		if _hk == "" and ELEM_WPN.has(_shot_key):   # the first six: what his element lays over his one weapon
			_wpn.merge(Dictionary(ELEM_WPN[_shot_key].get(String(GearData.WEAPON_CLASS.get(weapon_id, "main")), {})), true)
		_wpn.merge(WeaponSteps.form_mods(weapon_id, _shot_key, weapon_form), true)   # its shape (by element where the hero has his own)
		if int(_wpn.get("spark_every", 1)) <= 0:
			_wpn.erase("spark_every")   # a hero whose twins have no every-3rd trick (Gizmo: they ricochet instead)
		if int(_wpn.get("charge", 1)) <= 0:
			_wpn.erase("charge")   # a sidearm with no charged shot (Solstice: her 5th shot wakes a mote; mastery must not bring it back)
		if _wpn.has("rate_per_level") and _shot_shape == "lance":   # the sniper rifle keeps its slow beat: what a level would add in pace it adds to the round
			_wpn["damage"] = float(_wpn.damage) * (1.0 + float(_wpn.rate_per_level) * (_weapon_lv - 1))
		elif _wpn.has("rate_per_level"):   # the cannon: slow because it hits hard, a little faster every level
			_wpn["interval"] = float(_wpn.interval) / (1.0 + float(_wpn.rate_per_level) * (_weapon_lv - 1))
		if not _steps.is_empty():   # level milestones: reach, blast, the charged shot, a wider stream
			if _wpn.has("range"):
				_wpn["range"] = float(_wpn.range) * float(_steps.range_x)
			if _wpn.has("splash") and String(GearData.WEAPON_CLASS.get(weapon_id, "")) == "heavy":
				_wpn["splash"] = float(_wpn.splash) * float(_steps.splash_x)
			if _wpn.has("charge"):
				_wpn["charge_mult"] = float(_wpn.get("charge_mult", 3.0)) + float(_steps.charge_mult_add)
			if _shot_shape == "stream" or _shot_shape == "lance" or _wpn.has("burst"):   # (the sniper s Lv.25 step: a fatter round; Nyx s: broader blades)
				_wpn["hit_radius"] = float(_wpn.hit_radius) * float(_steps.stream_wide)
		if not _mastery.is_empty():   # mastery step 5 bends the class trick
			if _wpn.has("charge") and int(_mastery.charge_minus) > 0:
				_wpn["charge"] = maxi(int(_wpn.charge) - int(_mastery.charge_minus), 2)
				_wpn["charge_mult"] = float(_wpn.get("charge_mult", 3.0)) + float(_mastery.charge_mult_add)
			if _wpn.has("spark_every") and int(_mastery.spark_minus) > 0:
				_wpn["spark_every"] = maxi(int(_wpn.spark_every) - int(_mastery.spark_minus), 1)
			if _wpn.has("splash"):
				_wpn["splash"] = float(_wpn.splash) * float(_mastery.splash_x)
				_wpn["splash_share"] = minf(float(_wpn.get("splash_share", 0.6)) + float(_mastery.splash_share_add), 1.2)
		_wpn_id = weapon_id
		_wpn_form = weapon_form
		_wpn_dirty = false
	return _wpn

# the same row for a MENU (the hero Stats sheet): his own version of the class, his shape, the level's pace,
# built the way _weapon() builds it in a fight (night round 5: the sheet read the plain class row only)
static func menu_weapon(hid: String, wkey: String, wlv: int, form: int) -> Dictionary:
	var cls: String = String(GearData.WEAPON_CLASS.get(wkey, "main"))
	var style: String = Heroes.style_of(hid)
	var r: Dictionary = Dictionary(WEAPONS[wkey]).duplicate()
	if HERO_WPN.has(hid):
		r.merge(Dictionary(HERO_WPN[hid].get(cls, {})), true)
	elif ELEM_WPN.has(style):
		r.merge(Dictionary(ELEM_WPN[style].get(cls, {})), true)
	r.merge(WeaponSteps.form_mods(wkey, style, form), true)
	if int(r.get("charge", 1)) <= 0:
		r.erase("charge")   # (Solstice: no charged shot)
	if r.has("rate_per_level") and Shots.shape_of(style, cls) == "lance":
		r["damage"] = float(r.damage) * (1.0 + float(r.rate_per_level) * (wlv - 1))
	elif r.has("rate_per_level"):
		r["interval"] = float(r.interval) / (1.0 + float(r.rate_per_level) * (wlv - 1))
	return r

# ---- auto-aim feel ----
var aim_turn_speed := 10.0
var aim_error := 0.05
var aim_lead_accuracy := 0.92
var aim_avoid_overkill := true
var aim_target_sticky := 40.0
var aim_ready_angle := 0.10
var idle_fire_ratio := 1.0           # auto-aim fires as fast as dragging (Rudy: same strength either way)
var idle_power := 1.0

# ---- run stats changed by cards ----
var fire_rate_mult := 1.0
var damage_mult := 1.0
var extra_projectiles := 0
var burst_count := 1
var _perk_twin := false            # hero perk: every 6th shot brings a twin
var burst_left := 0
var burst_timer := 0.0
var burst_dir := Vector2.UP
var burst_tid := -2
var pilot_hp_max := 100.0           # the pilot's HP (instead of three hearts, dev172): Heroes.stats "hp"
const MAGNET_BASE := 90.0           # gem pull range at the start of a run (px); each Magnet card adds 30
var magnet_radius := MAGNET_BASE
var magnet_level := 0
const BASE_SHIELD := 140.0       # the base before gear (Gear's Stats page reads these too)
const BASE_HULL := 100.0
var hull_max := 100.0
var shield_max := 150.0
var card_levels := {}

# ---- state ----
var stage := 1
var elite := false
var promo := -1                   # the promotion trial being fought (Promotion.RANKS index), -1 = a normal stage
var _promoted := false            # this win earned the next rank (end screen)
var horde := false                # HORDE mode (dev172): endless waves, beat your best; save "best_horde"
var daily := false                # the DAILY CHALLENGE (Promotion.daily_*): three twists, one reward a day
var boss_rush := false            # BOSS RUSH (BossRush): every boss you have beaten, in a row, against the clock
var _rush := {}                    # what the run paid (BossRush.finish; end screen)
var _kit_on := false              # an anomaly week: this fight uses the event s given kit (Events.kit_save), not the player s
var event_run := false            # a WEEKLY EVENT fight (Events): the week's twists, event points at the end
var _event_points := 0            # what this fight paid (end screen)
var _abilities_used := 0          # times the ability was fired this fight (Contracts)
var _season_xp := 0               # season XP this fight paid (Season; end screen)
var _season_up := false           # it filled a tier
var _daily_reward := {}           # what today's first win paid (end screen)
var _daily_res := {}              # Promotion.daily_finish: steps reached, newly paid, the streak
var bounty := ""                  # a STAGE BOUNTY fight (Bounties): the restriction's kind, "" = none
var _bounty := {}                 # what the win paid (Bounties.finish; end screen)
var _horde_best := 0              # the best wave count before this run
var _horde_new_best := false
var _horde_pay := {}              # the milestones this run paid for the first time (Horde.finish; end screen)
var etrial := {}                  # an element trial (Promotion.take_etrial): {"el", "step"}; {} = none
var _etrial_first := false        # this win cleared the step for the first time
var _etrial_reward := {}          # what it paid (end screen)
var _mods: Array = []             # the trial advantages and disadvantages in force (Promotion.MODS)
var _twist := false                # the mods are today's stage twist, not a trial's
var _bug_speed := 1.0             # Swift bugs
var _spit_mult := 1.0             # Double spit
var waves: Array = []
var wave_index := 0
var wave_queue: Array = []        # enemy ids still to spawn this wave
var stat_peak := 0                # the most enemies on the field at once this stage (the sim prints it)
var wave_spawn_t := 0.0
var stage_cleared := false
var soldier_pos := Vector2(240, 620)
var dragging := false
var drag_id := -1
var last_touch := Vector2.ZERO
var pilot_hp := 100.0
var _def := 0.0                     # the hero's DEF: damage to the pilot x (1 - _def)
const GOO_DMG := 25.0               # a Spitter glob on the pilot (about four hits of base HP)
var shield := 150.0
var hull := 100.0
var score := 0
var kills := 0
var coins_earned := 0
var time_alive := 0.0
var fire_timer := 0.0
var game_over := false
var paused := false
var picking := false              # card pick screen open
var run_xp := 0.0
var run_level := 1
var refreshes := 1
var hit_t := 9.0                  # seconds since the shield was last hit
var inv_t := 0.0                  # pilot invulnerability after a hit
var shake := 0.0                  # screen shake strength (0..1), set by hits, fades fast
var _shake_clock := 0.0           # the shake's own clock: game time, but not slowed by a hitstop
var hitstop := 0.0                # a moment of slow motion after a big kill (s)
var bullets: Array = []
var enemy_bullets: Array = []
var enemies: Array = []
var spawned: Array = []            # enemies born this frame (spore pods), joined after the enemy update
var _seen: Array = []              # enemy types this player has met (save "seen_enemies")
var _cards_seen_k := {}           # card ids in save "cards_seen" (night round 6: _pick_card reads the save only for a new one)
var _intro := {}                  # the "new enemy" card showing now: {id, t}
var gems: Array = []
var stage_unlocked := 1           # from the save: decides which base slots are open (Base.slot_open)
var game_speed := 1.0             # x1 / x1.5 (after stage 10) / x2 (store pack); saved as "game_speed"
var _speed_pack := false           # save "speed_pack" (read at stage start)
var _cards_open := false          # the "your cards" panel is showing (the game is paused meanwhile)
var _cards_view: Control
var _xp_gain := 0                 # pilot XP this run (end screen), _xp_bonus of it for a first clear
var _xp_bonus := 0
var _first_win := false           # the first win of a save (no DAMAGE block on its end card)
var _took_damage := false         # any hit on the base or pilot this run (3 stars need none)
var _gems_got := 0                # gems collected this run (missions, trophies)
var _kills_by := {}               # enemy type -> kills this run
# from the equipped gear (GearData.stats), set at stage start
var _magnet_base := MAGNET_BASE
var _recovery := 1.0
var _gem_xp_mult := 1.0
var _coin_mult := 1.0
var _salvage_bonus := 0.0         # the Salvage card's share (+0.15 a level): it multiplies _coin_mult, so it is the same +% at every stage
var _pilot_xp_mult := 1.0         # Solar gear: more pilot XP per run
var _bolt_set := "ion"             # the weapon's set: its colour on the pilot's bolts (Luna's bolts recoloured)
var _elem_mult := 1.0              # the hero's element vs this planet's family (Heroes.element_mult): x1.2 where the planet is weak to it, else 1.0
var _drone_mult := 1.0             # the DRONE BODY element vs this planet (DroneData.body_element): its own, not the hero (Rudy)
# hero cards (Cards "hero", dev172): each hero has one card of his own and its overcharge
var _hero_id := "rook"
var _twin_every := 0               # Rook: every Nth bolt fires a twin (4, 3, 2)
var _twin_bonus := false           # its overcharge: twins +15%
var _weld_count := 0               # Sparks: bolts arc to this many bugs ...
var _weld_every := 3               # ... every 3rd bolt (overcharge: every bolt)
var _freeze_level := 0             # Frost: hits slow 20% a level
var _shatter := false              # its overcharge: a slowed bug that dies blasts its neighbours
var _phase_bonus := false          # Hollow overcharge: +30% damage per bug passed
var _burn_level := 0               # Ember: hits set bugs burning (5% HP/s, longer per level)
var _burn_spread := false          # its overcharge: a burning bug that dies spreads the fire
var _fire_patches: Array = []      # burning patches a burning bug leaves when it dies (Afterburn overcharged, dev209)
# damage numbers (Rudy, dev172): per bug, batched over a quarter second; crits big and gold
var _dmg_acc := {}                 # enemy id -> {"v": damage so far, "t": when it started, "pos"}
const DMG_BATCH := 0.25
const DMG_SHOW := 10.0             # damage is tiny inside (a bolt ~1.0): shown x10 so a hit reads "10", a crit "CRIT 15"
var _move_mult := 1.0              # the hero's build (Heroes): small heroes slide faster under the finger, bulky ones slower
var _shards_got := {}              # hero shards won on this stage (the end screen)
var _shards_spot := {}             # the Spotlight hero's own shards when the boss shards went to another hero (the end screen, a tile of its own)
var _gift_got := ""                # the hero the first boss gave on this win (Heroes.boss_gift), "" = none
var _mats_got := {}                # materials won on this stage (materials.gd; the end screen)
var _coins_f := 0.0
var _shield_regen := 1.0
var _pierce5 := false
var _pierce_every := 5
var _chill_bonus := 0.0            # Frost's passive on the higher steps: extra slow
var _shot_n := 0
var _stars_got := 0
var _hq_counted := false   # HERO QUESTS (hero_quests.gd): this fight has been added to the hero on duty
var _hq_boss := false      # HERO QUESTS: a real boss (not a mini-boss) was killed in this fight, whatever the mode or stage number
var _hq_k := 0             # HERO QUESTS: which spot counts the hero on duty's own kind (HeroQuests.CODE_*; 0 = none, the Try window)
var _hq_n := 0             # ... and how many this fight (added once at the end; kept in the resume note)
var _level_before := 1
var _level_after := 1
var _fuel_got := 0   # the Fuel this fight's pilot level ups paid (Energy.LEVEL_FUEL; the end card says it)
var fxs: Array = []               # short effect sprites {tex, pos, size, rot, life, max, grow, col}
var _fx: Node2D                   # additive effect layer
var _eb_layer: Node2D             # the enemy shots, over the bugs and the hero (_draw_eb_layer)
var _cv: CanvasItem = null        # where the shot pictures go while they are drawn (_eb_layer), else null = the fight itself
var _hc: Node2D                   # top bar layer (_draw_hud draws on it)
var _fx_tex := {}
var stat_pilot_dmg := 0.0
var stat_special_dmg := 0.0   # the share of it the Specialty weapon did (for the sim)
var stat_turret_dmg := 0.0
var _dmg_by := {}                 # damage by source this run: "hero", "drone", each turret type (the pause + clear stats, dev199)
var _coin_refreshes := 0          # card refreshes bought with CRYSTALS in this fight, after the free ones (run coins until 2026-11-27)
var _ad_refreshes := 0            # and those paid by watching an ad
const REFRESH_CRYSTALS := [5, 10, 20, 40]   # the 1st, 2nd, 3rd paid refresh of a fight; the last holds
const DOUBLE_CHANCE := 0.2        # how often a pick offers one of its cards twice for an ad
var _double_force := 0             # captures: 1 = every pick carries the offer
var sparks: Array = []
var rings: Array = []
var _pops: Array = []              # enemy deaths drawn with Luna's pop frames (fx/death/, light, additive): only while they exist
var floaters: Array = []
# LUNA'S DEATH POP (job 5, tools/cut_fx5.gd -> fx/death/pop_0..4.png + sparks_0..3.png): loaded once a run of the
# game. Empty while she has not painted them: an enemy's death is then the old thin ring and dots (_burst).
static var _pop_tex: Array[Texture2D] = []
static var _dspark_tex: Array[Texture2D] = []
static var _death_loaded := false
const DEATH_SPARK_PX := 10.0       # how big a spark picture is drawn (the old dot was 4 px across, its picture has a glow round it)
# LUNA'S JOB 6 (tools/cut_fx6.gd -> fx/ability/*.png, fx/boss/blast_0..5, shock, debris_0..3): loaded once a run
# of the game. A list stays empty while she has not painted it: that moment keeps today's code-drawn look.
static var _ab_tex: Dictionary = {}           # ability picture name -> Array[Texture2D] (frames; the ink's three blots)
static var _blast_tex: Array[Texture2D] = []
static var _shock_tex: Texture2D = null
static var _debris_tex: Array[Texture2D] = []
static var _fx6_loaded := false
const FX6_AB := {"avalanche_front": 3, "ink_cloud": 3, "roar_wave": 1, "junk_fall": 1, "mirage_phantom": 2, "night_watch_ring": 1}
const ROAR_MID := 0.59   # where the centre of the ring sits on roar_wave.png (share of its height from the top)
const BOSS_BLAST_T := 0.9          # her blast plays over the old burst's longest light (the last ring, 0.5 + 0.2 * 2 s)
const BOSS_BLAST_PX := 640.0       # how wide the blast grows (the old novas and rings spread from ~300 to ~840 px)
const DEBRIS_PX := 22.0            # a debris piece (its spark was a 4 px dot)
var _boss_fx: Array = []           # the boss burst's blast and shock rings with her pictures (light layer)
# LUNA'S JOB 7 (tools/cut_fx7.gd -> fx/base/*.png, fx/cast/*.png): the base's Core Pulse and theme powers, the
# hero's cast. Loaded once a run of the game; a name stays out while she has not painted it, and that moment keeps
# today's look. Pictures only: no number of any power changed.
static var _fx7: Dictionary = {}              # picture name -> Array[Texture2D] (frames)
static var _fx7_loaded := false
const FX7_PICS := {"base/pulse_wave": 1, "base/bastion_wave": 1, "base/missile": 1, "base/missile_flame": 3, "base/missile_blast": 1,
	"base/lifeline_wave": 1, "base/nova_star": 1, "base/gold_burst": 1, "cast/flare": 3, "cast/aura": 4}
const FX7_WAVE_RING := 0.76    # where the ring sits on pulse_wave.png / lifeline_wave.png (share of the half width)
const FX7_AURA_MID := 0.65     # where the hollow of the aura ring sits on aura_*.png (share of its height from the top)
const MISSILE_FLY := 0.18      # War Machine: a missile's flight from the core to its bug (the damage is already done)
const MISSILE_GAP := 0.015     # ...one after another, a salvo (12 missiles: the last lands about 0.35 s after the press)
const MISSILE_LEN := 40.0      # a missile on screen, long side
var _fx7_live: Array = []      # moments drawn with her pictures: {kind, born, ...}
var _aura7_end := -1.0         # the hero's aura shows until this time_alive (his cast; the whole of a timed move)
var _aura7_start := -1.0
var next_enemy_id := 0
var stat_shots := 0
var stat_hits := 0
var stat_hit_bullet := 0
var stat_hit_diver := 0
var stat_dodges := 0
var stat_feints := 0
var hive_brains := true           # debug: false turns off flit, dodge and feint (simulator comparisons)
var _stars: Array = []
var _city: Array = []
var _tex := {}
var _gem_tex: Array[Texture2D] = []   # the four gem pictures by tier (_load)
var _safe_top := 0.0              # notch / camera cutout height (SafeAreaMargin.top_inset)
var _hp_lost := 0.0               # this stage (star objective 3: lose under Promotion.UNTOUCHED_SHARE of his health; _hp_share)
var _vacuum_t := 0.0              # > 0: every pickup flies to the pilot (wave end)
var _wave_t := -1.0                # the wave timer: seconds left before the next wave comes anyway (-1 = not running)
var _wave_t_max := 0.0             # its length on this stage (0 = no timer)
var _wave_armed := false           # the timer has started for this wave
const SMALL_GLOW_AT := 34.0          # enemies drawn smaller than this get a soft light behind them
# TOUGHER BUGS GLOW RED (Rudy 2026-12-03): in an Elite stage, an Expedition elite fight, a Champion stop and an
# Enraged pack every bug is tougher than usual, and each gets a soft red light behind its own picture, pulsing
# gently (_draw_tough_glows, all in one batch under the bodies), so the player sees it at a glance. No text; ordinary
# fights look as before. Worked out once a fight (_tough_fight), read every frame.
var _tough_glow := false
const TOUGH_GLOW_COL := Color(1.0, 0.16, 0.1)
const TOUGH_GLOW_A := 0.45        # how strong at its faintest; the pulse adds up to TOUGH_GLOW_PULSE on top
const TOUGH_GLOW_PULSE := 0.25
const TOUGH_GLOW_R := 0.66        # its radius, against the size the bug is drawn at (a little past the body: a rim)
const TOUGH_GLOW_KEY := 20        # Backdrop._glow picture: each of its discs 20 / 250 strong (fades all the way out: no hard disc)
var _outro_t := -1.0              # >= 0: stage won, the closing flight is playing
var _outro_lift := -1.0           # when (in _outro_t) he lifted off
var _press := {}                 # finger down: {pos, t, moved} (long-press on a turret shows its range)
var _boss_bar_hp := 0.0           # the white "damage taken" chunk that trails the boss bar
# the hero's HP bar and the XP bar glide (motion pass 2026-12-02): a pale "lost" chunk that holds, then shrinks;
# the XP fill chases its value and wraps through the end on a level-up. _hud_bars_step / _draw_hud.
var _hp_seen := -1.0
var _hp_lag := -1.0
var _hp_hold := 0.0
var _hp_flash := 0.0
var _xp_shown := -1.0           # in levels: run_level + the share of the next one
var _xp_flash := 0.0
var _boss_bar_max := 0.0
var _boss_bar_in := 0.0           # 0 -> 1 as the boss bar slides in
var _boss_flash := 0.0            # the bar flashes when a layer breaks
var _aegis_flash := 0.0           # the Aegis shell flares when the card is picked
# card overcharges (third pick of a card, Cards.OVERCHARGE)
var _crit6 := false
var _crit_rate := 0.05            # chance a bolt crits (gear milestones)
var _crit_dmg := 1.5              # a crit hits this many times as hard
var _base_dr := 0.0               # the base takes this much less damage
var _burst_pierce := false
var _gem_shield := false
var _shield_rate := 0.0            # Shield Recharge card: share of the max shield restored per second
var _regen_every := 0.0           # Field Medic card: the hero gets 1% of his health back every this many seconds (0 = never)
var _regen_t := 0.0
var _shield_dr := 0.0              # Shield Surge overcharged: hits on the shield this much weaker
var _radar_heal := false           # Radar Sweep overcharged: a caught runner mends the shield
var _wave_coins := false           # Rich Seam overcharged: a pile of coins after every wave
var _pulse_bonus := 0.0            # Core Overload overcharged: the Core Pulse stands this much longer
var _hull_rate := 0.0              # its overcharge: share of the max hull per second
# new cards and fusions
var chain_level := 0              # Chain Spark: every 5th bolt sparks to this many bugs
var _chain_mult := 1.0
var _chain_every := 5             # Chain Spark: every Nth shot chains (4 from its third level)
var _hero_lv := 1                 # the hero s level: which cards and evolutions he has unlocked (Cards.UNLOCK)
var _hero_picks := 0              # hero cards taken this stage: every third earns an evolution pick
var _evo_due := 0                 # evolution picks owed
var _burst_pen := 0.35            # how much each extra burst shot slows the trigger (Burst Fire level 3: 0.28)
var _twin_dmg := 1.0               # Twin Trigger: how hard the twin hits (1.4 from its third level, 1.8 at the top)
var _split_n := 0                 # Split Shot: side shots thrown...
var _split_every := 4             # ...every Nth volley...
var _split_dmg := 0.6             # ...each hitting this share of the main shot
var _seek := 0.0                  # Seeker: how hard a shot turns toward the nearest bug, radians a second
# FIVE NEW CARDS (Rudy 2026-11-18)
var _od_need := 0                 # Overdrive: kills that fill the meter (0 = the card is not held)
var _od_len := 4.0                # seconds of charged shots when it is full
var _od_k := 0                    # kills in the meter
var _od_t := 0.0                  # seconds of Overdrive left
var _od_pierce := false           # its top level: the charged shots pierce
var _rico_n := 0                  # Ricochet: how many times a shot bounces on to another bug
var _rico_keep := 0.6             # the share of its hit a bounce keeps
var _shrap_n := 0                 # Shrapnel: shards a killed bug throws
var _shrap_dmg := 0.35            # the hit of a shard, as a share of one of your shots
var _shrap_chain := false         # its top level: bugs killed by shards burst too
var _shove := false               # Heavy Caliber at its top level: hits shove bugs back
var _parts_got := {}              # upgrade parts picked up this run (Parts)
var _gear_got := {}               # the gear copy this clear dropped ({id, rarity}, GearData)
var _drone := {}                  # the sidekick from Gear (DroneData.read): body, pod, level
var _drone_on := false
var _drone_cd := 0.5
var _drone_aim := -PI / 2.0
var _drone_flash := 0.0
var _drone_guard := 0.0
var _drone_beam := {}
static var XP_STEEP := 18           # past this run level each pick costs half as much again (a dial for the simulator: SIM_STEEP)
# THE CROWD (Rudy 2026-11-18: pressure by MORE ENEMIES ON SCREEN, not harder hits). Eased in over stages 6-15 (_crowd).
static var COINS_ON_SCREEN := false   # false = coins are banked at once and never drawn (set true to bring the pickups back)
static var CROWD := 2.1           # how many bugs a wave brings (bosses not counted); XP and coins a kill are divided by it
static var CROWD_HP := 0.7        # the health of each of them (was 0.8; difficulty pass 2: weaker bugs, the same count)
static var CROWD_PACE := 1.6      # how fast a wave arrives: bigger groups, shorter gaps (was 1.8; difficulty pass 2)
static var CROWD_CAP := 28        # with this many on the field the next group waits longer
var _xp_cut := 1.0                # Quick Study overcharged: levels need less XP
var _aegis_heal := false
var _railstorm := false
var _barrage := false
var _barrage_n := 0
var _bastion := false
# dev110 cards (batch B)
var pierce_level := 0            # Piercing Rounds: bugs a bolt passes through
var _pierce_bonus := false        # its overcharge: +25% damage per bug pierced
var _talents := 0                 # talent map nodes bought (Talents, dev197): gates the talent cards
var _salvage := false             # Salvage overcharged: every 10th kill drops a part
var _salvage_n := 0
var _second_wind := 0             # Second Wind card level: once a run, a killing blow heals instead (0 = used / none)
var _wind_used := false           # Second Wind has saved him in this fight: once a fight, a later level of the card does not bring it back (sweep 2026-12-02)
var _hurt_edge_t := 0.0           # the red flash round the screen edge, from the moment a hit lands (_draw_hurt_edge)
var _auto_hint := false           # THE FIRST FIGHT WITH AUTO OPEN: a soft ring breathes out from its button until it is tapped (save "auto_hinted")
var _mirror := 0                  # Mirror Shell card level: a bolt that stops a shot throws it back
var _mirror_through := false      # its overcharge: the bolt flies on
var frost_level := 0              # Frost Rounds: hits slow bugs
var _frost_bonus := false         # its overcharge: slowed bugs take +20%
var _overdrive := false           # Rapid Pulse overcharge: 3 s of double fire every 8 s
var _thunder := false             # Thunder Lance fusion: every pierced bug sparks
var zaps: Array = []              # spark arcs {a, b, life}

# ---- pilot animation ----
var prev_soldier_x := 240.0
var prev_soldier_y := 620.0
var vy_smooth := 0.0
var bank_smooth := 0.0
var draw_bank := 0.0
var gun_sway := 0.0
var gun_recoil := 0.0
var gun_raise := 0.0
var idle_aiming := false
var auto_on := false               # AUTO: the autopilot flies and aims while no finger is down (save "auto_play")
var _preview := false              # this fight runs inside the Weapon page s Try window
var _firing_up := false            # manual: firing straight up this frame (finger down or not)
var _auto_btn: Button
var _speed_btn: Button = null   # the hit area over the x1 speed frame (hidden until a second speed opens)
var idle_aim_ang := -PI / 2.0
var aim_goal := -PI / 2.0
var aim_target_id := -2
var facing := 1.0
var facing_s := 1.0               # eases toward facing, so turning round squeezes instead of snapping
var anim := PilotSprite.Anim.new()
var _rig_view: PilotRigView        # the new cut-out pilot (PilotRig.ENABLED); null = painted PilotSprite

# ---- UI ----
var hud_font: Font = preload("res://fonts/inter_text.tres")   # Inter 600, the game's text font (the battle's style pass, 2026-11-10)
var title_font: Font = preload("res://fonts/oxanium_heavy.tres")   # Oxanium 800: titles, numbers, buttons
var _hud_title := ""               # the top bar strings, rebuilt only when they change (efficiency pass, 27)
var _hud_title_key := -2
var _hud_num := ""
var _hud_nx := 18.0
var _hud_clock := "00:00"
var _hud_clock_s := -1
var _pause_btn: Button
var _pause_panel: Control
var _card_panel: Control
var _end_panel: Control
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	_preview = get_viewport() is SubViewport   # the Weapon page s Try window (FightPreview): the real fight, nothing saved
	rng.randomize()
	Sfx.apply_from(_read_save())   # sound on/off (pause menu, Settings)
	Music.apply_from(_read_save())
	if not _preview:
		Music.play("battle")
	PilotSprite.load_style()
	_stars = Backdrop.make_stars(90, 11)
	_city = Backdrop.make_city(44, 7)
	for id in []:   # (was StageData.ENEMIES: the old flat bug pictures, loaded for every fight and never drawn; performance pass 2026-11-30)
		if String(StageData.ENEMIES[id].tex) == "":
			continue   # drawn in code (spore pods)
		_tex[id + "_up"] = load("res://enemies/%s_up.png" % id)
		_tex[id + "_down"] = load("res://enemies/%s_down.png" % id)
	for n in ["body_scout", "body_striker", "body_warden", "pod_blaster", "pod_beam", "pod_missile", "body_spark", "body_wisp", "body_bat", "pod_repair", "pod_magnet"]:
		if not ResourceLoader.exists("res://drone/%s.png" % n):
			continue
		_tex[n] = load("res://drone/%s.png" % n)
	for b in ["scout", "striker", "warden", "spark", "wisp", "bat"]:   # Luna'"'"'s drone parts (dev160, round 2 dev184), when cut
		if ResourceLoader.exists("res://drone/%s_hull.png" % b):
			_tex["hull_" + b] = load("res://drone/%s_hull.png" % b)
			_tex["thruster_l_" + b] = load("res://drone/%s_thruster_l.png" % b)
			_tex["thruster_r_" + b] = load("res://drone/%s_thruster_r.png" % b)
			for extra in ["extra", "glow"]:
				if ResourceLoader.exists("res://drone/%s_%s.png" % [b, extra]):
					_tex["%s_%s" % [extra, b]] = load("res://drone/%s_%s.png" % [b, extra])
	for n in ["blaster", "beam", "missile"]:
		_fx_tex["drone_flash_" + n] = load("res://drone/flash_%s.png" % n)
	for i in 4:
		_tex["gem_%d" % i] = load("res://pickups/gem_%d.png" % i)
		_gem_tex.append(_tex["gem_%d" % i])   # (by tier, no key string a gem a frame: night round 6)
	_tex["goo"] = load("res://fx/goo.png")
	_tex["ui_heart"] = load("res://icons/ui_heart.png")
	_tex["ui_coin"] = load("res://icons/ui_coin.png")
	for n in []:   # (the turret socket lids: loaded and never drawn since the turrets left)
		_tex[n] = load("res://base/%s.png" % n)
	for k in Parts.ORDER:   # part pickups (was loaded every frame while one lay on the field)
		if ResourceLoader.exists("res://parts/%s.png" % k):
			_tex["part_" + k] = load("res://parts/%s.png" % k)
	for n in FX_NAMES:
		_fx_tex[n] = load("res://fx/%s.png" % n)
	_death_load()   # Luna s death pop (fx/death/), when it is there
	_fx6_load()   # Luna s job 6 (fx/ability/, the boss blast in fx/boss/), when it is there
	_fx7_load()   # Luna s job 7 (fx/base/, fx/cast/), when it is there
	_bfx_load()   # Luna s boss shots (fx/boss/)
	if ResourceLoader.exists("res://fx/meteor.png"):   # SET-PIECES: the meteor cut from her Ember Crossing painting (tools/cut_meteor.gd)
		_met_tex = load("res://fx/meteor.png")
	_mx.setup()   # Luna s motion extras (motion_fx.gd, fx/motion/)
	# Luna s effects pack 1 (tools/cut_fx1.gd -> fx/pack1/): each picture replaces a code-drawn shape
	# when it is there; the code shapes stay as the fallback
	for n in P1_NAMES:
		if ResourceLoader.exists("res://fx/pack1/%s.png" % n):
			_p1[n] = load("res://fx/pack1/%s.png" % n)
	if _p1.has("burst_ring"):   # her new ring is a true circle with nothing cut off; the ring is 0.57 of the picture
		_fx_tex["nova"] = _p1["burst_ring"]
		_nova_k = 1.75
	for n in P2_NAMES:
		if ResourceLoader.exists("res://fx/pack2/%s.png" % n):
			_p2[n] = load("res://fx/pack2/%s.png" % n)
			if n.begins_with("strike_"):   # a planet hazard landing: played through the effect list (_fx_add)
				_fx_tex[n] = _p2[n]
	# effects (shots, hits, glows) are drawn on their own layer with additive light
	_fx = Node2D.new()
	var fx_mat := CanvasItemMaterial.new()
	fx_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_fx.material = fx_mat
	if PilotRig.ENABLED:
		_rig_view = PilotRigView.new()
		_rig_view.fight = true   # a hero with fight pieces flies from above, in moving parts (HeroFight)
		_rig_view.height = PILOT_HEIGHT
		add_child(_rig_view)
	_eb_layer = Node2D.new()   # the enemy shots: above the hero, under the light layer (_draw_eb_layer)
	_eb_layer.draw.connect(_draw_eb_layer)
	add_child(_eb_layer)
	_fx.draw.connect(_draw_fx)
	HomeProp.load_drone()   # Wingman Drone card
	add_child(_fx)
	# the top bar (and boss bar, NEW ENEMY card) on a layer above the pilot and effects but
	# below the menus, so he flies BEHIND it when he leaves the stage
	_hc = Node2D.new()
	_hc.draw.connect(_draw_hud)
	add_child(_hc)
	for n in ["hive_hatchling"]:
		_tex[n] = load("res://enemies/%s.png" % n)
	_load()
	_tough_glow = _tough_fight()   # (a red light behind tougher bugs: TOUGHER BUGS GLOW RED)
	_build_ui()
	_start_stage()

func _load() -> void:
	var d := _read_save()
	stage = int(d.get("selected_stage", 1))
	if not bool(d.get("selected_elite", false)):   # never past the stages opened (a skipped stage once left 11 chosen with 10 open)
		stage = clampi(stage, 1, maxi(int(d.get("stage_unlocked", 1)), 1))
	elite = bool(d.get("selected_elite", false))
	# a promotion trial (Promotion): the save asks once, then the ask is cleared so Home's
	# Play goes back to the normal stage
	promo = Promotion.take(d)
	etrial = Promotion.take_etrial(d)
	horde = String(d.get("selected_mode", "normal")) == "horde"
	if horde:
		_write_save({"selected_mode": "normal"})
		stage = clampi(int(d.get("stage_unlocked", 1)) - 1, 1, StageData.MAX_STAGE)   # built from your best Standard stage
		elite = false
		_horde_best = int(d.get("best_horde", 0))
	run_mode = String(d.get("selected_mode", "normal")) == "run" and not Runs.active(d).is_empty()
	if run_mode:   # an Expedition fight (Runs): the map page chose the stop
		_write_save({"selected_mode": "normal"})
		_run = Runs.active(d)
		_rc_on = RouteCards.on(_run)   # EXPEDITION CARDS: no XP gems, no card picks in this fight; the run s cards are put on in _run_begin
		stage = Runs.stage_for(_run, _run_kind())
		elite = false
	event_run = String(d.get("selected_mode", "normal")) == "event"
	if event_run:
		_write_save({"selected_mode": "normal"})
		stage = Events.stage(d)
		elite = false
	boss_rush = String(d.get("selected_mode", "normal")) == "bossrush"
	if boss_rush:
		_write_save({"selected_mode": "normal"})
		stage = BossRush.stage(d)
		elite = false
	daily = String(d.get("selected_mode", "normal")) == "daily"
	if daily:
		_write_save({"selected_mode": "normal"})
		stage = Promotion.daily_stage(d)
		elite = false
	var bst := Bounties.take(d)   # a stage bounty (Bounties): that stage again under one restriction
	bounty = Bounties.kind_of(bst) if bst > 0 else ""
	if bounty != "":
		_write_save({"selected_mode": "normal"})
		stage = bst
		elite = false
	if not etrial.is_empty():
		_write_save({"selected_mode": "normal"})   # the ask is used once, like every other mode (it stayed in the save: Home's PLAY then started the same trial again)
		stage = int(Promotion.ETRIAL_STAGES[int(etrial.step)])
		elite = false   # never fought in Elite because Home has Elite picked
	if promo >= 0:
		_write_save({"selected_mode": "normal"})
		stage = int(Promotion.RANKS[promo].stage)
		elite = false
	# RESUME AFTER A CRASH: Home said yes (save "resume_go"): this fight picks up the noted one
	_resume = {}
	if bool(d.get("resume_go", false)):
		var rs = d.get("resume", {})
		_write_save({"resume_go": false})
		var rs_hero := String(rs.get("hero", "")) if typeof(rs) == TYPE_DICTIONARY else ""
		if rs_hero != "" and rs_hero != Heroes.selected(Heroes.read(d)):   # another hero on duty now: the note's cards are not his (night round 2)
			rs = {}
			_write_save({"resume": {}})
		if typeof(rs) == TYPE_DICTIONARY and not rs.is_empty() and _resume_ok():
			_resume = rs
			stage = clampi(int(rs.get("stage", stage)), 1, StageData.MAX_STAGE)
			elite = bool(rs.get("elite", false))
	_heat_load(d)   # HEAT (LONGEVITY-MAP.md): the planet's chosen step, on a plain Campaign stage of a cleared planet

# THE END OF A FIGHT IN ONE WRITE (night round 6): _end_run used to write the whole save 6 to 8 times in one
# frame (resume note, mastery, contracts, hero quests, season, the mode's own keys, the results, the stats),
# about 112 ms on this PC. While _save_batch is on, _write_save keeps each patch (as the file would give it
# back: through JSON) and _read_save lays them over what is on disk, so every step reads exactly what it
# read before; _end_flush then writes it all once, with the run's stats (Progress.record_run_in).
var _save_batch := false
var _save_pending := {}

func _read_save() -> Dictionary:
	if _preview:
		return FightPreview.save.duplicate(true)
	var out := {}
	if SaveIO.exists():   # (no second open of the file here: SaveIO reads it; night round 6)
		var d = SaveIO.read()
		if typeof(d) == TYPE_DICTIONARY:
			DevTools.on = bool(d.get("dev_mode", false))
			out = d
	if _save_batch:
		for k in _save_pending:
			out[k] = JSON.parse_string(JSON.stringify(_save_pending[k]))
	return out

func _write_save(patch: Dictionary) -> void:
	if _preview:
		return
	if _save_batch:
		for k in patch:
			_save_pending[k] = JSON.parse_string(JSON.stringify(patch[k]))
		return
	var d := _read_save()
	for k in patch:
		d[k] = patch[k]
	SaveIO.write(d)   # the safe write (save_io.gd)

# ------------------------------------------------------------------ setup

func _start_stage() -> void:
	stat_peak = 0
	_boss_falling = false
	waves = Promotion.waves(promo) if promo >= 0 else (Promotion.etrial_waves(int(etrial.step)) if not etrial.is_empty() else StageData.waves(stage))
	if daily:
		waves = Promotion.daily_waves(stage)   # Today s Mission: the stage s waves in the scenario s shape
	if boss_rush:
		waves = [BossRush.wave(0)]   # endless: each next round is built as it comes
	if run_mode:
		waves = Runs.fight_waves(_run, _run_kind())   # WHO he faces is the run s roll (its families, its boss); `stage` is only HOW TOUGH (Runs.diff_stage)
	if horde:
		waves = [Horde.wave(stage, 0)]
	wave_index = 0
	_fz_modes_start()   # HORDE AND BOSS RUSH GROW WITH YOU: one scale for everyone, a start that fits the kit (LONGEVITY-MAP.md item 5)
	_wave_kind = ""
	stage_cleared = false
	_vacuum_t = 0.0
	_outro_t = -1.0
	_outro_lift = -1.0
	game_over = false
	pilot_hp = 100.0
	pilot_hp_max = 100.0
	shield_max = BASE_SHIELD
	hull_max = BASE_HULL
	shield = shield_max
	hull = hull_max
	score = 0
	kills = 0
	coins_earned = 0
	time_alive = 0.0
	run_xp = 0.0
	run_level = 1
	refreshes = 1
	card_levels = {}
	_crit6 = false
	_burst_pierce = false
	_gem_shield = false
	chain_level = 0
	_twin_every = 0
	_twin_bonus = false
	_weld_count = 0
	_weld_every = 3
	_freeze_level = 0
	_shatter = false
	_salvage = false
	_salvage_n = 0
	_second_wind = 0
	_wind_used = false
	_hurt_edge_t = 0.0
	_mirror = 0
	_mirror_through = false
	_phase_bonus = false
	_burn_level = 0
	_burn_spread = false
	_dmg_acc = {}
	_variants_seen = {}
	_shield_rate = 0.0
	_regen_every = 0.0
	_regen_t = 0.0
	_shield_dr = 0.0
	_radar_heal = false
	_wave_coins = false
	_pulse_bonus = 0.0
	_hull_rate = 0.0
	_chain_mult = 1.0
	_chain_every = 5
	_hero_picks = 0
	_evo_due = 0
	_burst_pen = 0.35
	_split_n = 0
	_twin_dmg = 1.0
	_split_every = 4
	_split_dmg = 0.6
	_seek = 0.0
	_od_need = 0
	_bc_reset()
	_hero_evo_reset()
	_hk_reset()   # the second six: their cards, passives and timed effects
	_hevo3_reset()
	_sig_aura = ""
	_od_len = 4.0
	_od_k = 0
	_od_t = 0.0
	_od_pierce = false
	_rico_n = 0
	_rico_keep = 0.6
	_shrap_n = 0
	_shrap_dmg = 0.35
	_shrap_chain = false
	_shove = false
	_xp_cut = 1.0
	_aegis_heal = false
	_railstorm = false
	_barrage = false
	_barrage_n = 0
	_bastion = false
	_fx7_live.clear()
	_aura7_end = -1.0
	pierce_level = 0
	_pierce_bonus = false
	frost_level = 0
	_frost_bonus = false
	_overdrive = false
	_thunder = false
	_fire_patches.clear()
	zaps.clear()
	_boss_bar_max = 0.0
	_boss_bar_in = 0.0
	stat_boss = {}
	_boss_ghosts.clear()
	_boss_trophy = {}
	fire_rate_mult = 1.0
	damage_mult = 1.0
	extra_projectiles = 0
	burst_count = 1
	burst_left = 0
	magnet_radius = MAGNET_BASE
	magnet_level = 0
	bullets.clear(); enemy_bullets.clear(); enemies.clear(); gems.clear()
	spawned.clear()
	var sv0 := _read_save()
	_heat_load(sv0)   # HEAT: read again for THIS stage (Next stage / Play again stay in the scene: a stale Heat rode along)
	_seen = Array(sv0.get("seen_enemies", []))
	_cards_seen_k = {}   # the cards this player has picked before (save "cards_seen"): a pick only reads the save for a new one
	for cid in Array(sv0.get("cards_seen", [])):
		_cards_seen_k[String(cid)] = true
	_ann_reset()
	sparks.clear(); rings.clear(); floaters.clear(); _pops.clear(); _boss_fx.clear()
	fxs.clear()
	stat_pilot_dmg = 0.0
	stat_special_dmg = 0.0
	stat_turret_dmg = 0.0
	_dmg_by = {}
	_coin_refreshes = 0
	_ad_refreshes = 0
	_runner_due.clear()
	_strikes.clear()
	_spots.clear()   # SPOTTERS: Next stage / Play again stay in the scene: a circle still closing rode into the new stage (review)
	_sp_reset()   # SET-PIECES: once a fight, and none carried into the next stage
	_spot_boss_due = -99.0
	_crate_due = -1.0
	_supply_pending = false
	_supplies_taken = 0
	_strike_cd = 8.0
	_streak_break()
	_streak_best = 0
	_lanes.clear()
	_runners_caught = 0
	_ult_live = 0.0
	var sv := _read_save()
	_kit_on = event_run and not _preview and Events.has_loadout()
	if _kit_on:   # an ANOMALY week (Events): the kit is read from a COPY with the week s loadout in it; `sv` is never written back
		sv = Events.kit_save(sv, stage)
	stage_unlocked = int(sv.get("stage_unlocked", 1))
	_speed_pack = bool(sv.get("speed_pack", false))
	# the pilot's gear: every slot boosts a battle stat, sets add bonuses (gear_data.gd)
	var gs := Heroes.stats(sv)   # the hero and his weapon (heroes, dev172)
	PilotRig.set_gear(sv)   # he holds the equipped weapon; visor and orb in the gear colours
	_win_pose_warm()   # the showcase pose the win card shows (loaded here, never on the win frame)
	HeroFight.apply_from(sv)   # Settings: the new hero motion (on unless switched off)
	HeroFight.warm(PilotRig.fight_hero)
	_elem_mult = Heroes.element_mult(String(gs.element), _cstage())   # his element against this planet's family
	_hero_id = String(gs.get("hero", "rook"))
	_hq_k = 0 if _preview else HeroQuests.code(_hero_id)   # HERO QUESTS: his own kind (never in the Try window)
	_hk_setup(gs)   # the second six (their own firing style, passives)
	_hero_lv = 99 if DevTools.on else Heroes.level(Heroes.read(sv), _hero_id)
	_drone_el = DroneData.body_element(String(DroneData.read(sv).body))
	_drone_mult = Heroes.element_mult(_drone_el, _cstage())
	# the trial twists (Promotion.MODS): advantages and disadvantages of this fight
	_mods = Promotion.mods_for(promo, etrial)
	if daily:
		_mods = Promotion.daily_mods()
	if event_run:
		_mods = Array(Events.theme().mods)
	_twist = false
	if heat > 0:
		_mods = Heat.mods(heat)   # HEAT: its own fixed twists, no daily pair
	if _mods.is_empty() and not elite and not horde and not _is_trial() and heat <= 0:
		_mods = Promotion.stage_twist(stage)   # today's pair on a Standard stage (planet 2 on)
		_twist = not _mods.is_empty()
	for m in _mods:
		_tex["tw_" + String(m)] = Promotion.mod_icon(m)   # the twist icons for the HUD banner, loaded once
	if not _mods.is_empty():
		_announce("twists", [])   # the twists' lines under the bar take their turn with the other announcements (after the star box)
	_bug_speed = Promotion.fx(_mods, "bug_speed")
	_spit_mult = Promotion.fx(_mods, "spit")
	shield_max *= Promotion.fx(_mods, "shield")   # (the twists numbers on the hero are applied in _mods_late, once his own are known)
	shield = shield_max
	_bolt_set = String(gs.element)   # bolts in the hero's element colour
	for bk in ["bolt", "bolt_rail", "bolt_spark", "bolt_heavy", "bolt_twin"]:
		if _fx_tex.has(bk):
			PilotRig.tinted(_fx_tex[bk], _bolt_set)   # made now, not in the middle of a draw
	damage_mult = gs.damage
	fire_rate_mult = gs.fire_rate
	aim_error = 0.05 / gs.aim
	aim_turn_speed = 10.0 * gs.aim
	pilot_hp_max = float(gs.get("hp", 100.0))
	if bounty == "glass":   # the Glass Hero bounty
		pilot_hp_max = maxf(roundf(pilot_hp_max * Bounties.GLASS_HP), 1.0)
	_def = clampf(float(gs.get("def", 0.0)), 0.0, float(gs.get("def_cap", 0.6)))   # ("def_cap": Tundra s Thick Hide is not eaten by the cap)
	pilot_hp = pilot_hp_max
	_recovery = gs.recovery
	_magnet_base = MAGNET_BASE + float(gs.magnet)
	magnet_radius = _magnet_base
	idle_power = gs.auto_fire
	_gem_xp_mult = gs.gem_xp * (Promotion.GEM_XP_MULT if _is_trial() and bounty == "" else 1.0)   # trials: cards come faster
	_coin_mult = gs.coins * StageData.coin_pay(stage)   # (the income dial, REVIEW-pods.md part E)
	_salvage_bonus = 0.0
	if _twist:
		_coin_mult *= Promotion.TWIST_COINS   # a twisted stage pays more
	_coin_mult *= Heat.pay(heat)   # HEAT: each step pays more (1.0 off Heat)
	_coins_f = 0.0
	_shield_regen = gs.shield_regen
	# the shield never regenerates (Rudy, dev108); the Ion 6-piece bonus makes it bigger instead
	shield_max *= gs.shield * gs.fortress
	shield = shield_max
	# combat stats from gear milestones (GearData.MILESTONE): crits, damage boost, the base
	hull_max *= gs.fortress
	hull = hull_max
	_crit_rate = gs.crit_rate
	_crit_dmg = gs.crit_dmg
	damage_mult *= 1.0 + gs.dmg_boost
	_base_dr = clampf(gs.base_dr, 0.0, 0.6)
	refreshes = 1 + int(gs.refreshes)
	_pierce5 = gs.pierce5
	_pierce_every = int(gs.get("pierce_every", 5))   # Hollow's piercing bolt comes sooner on the higher steps (ASCEND)
	_ult_cd = float(gs.get("ability_cd", 40.0))   # shorter on the higher rarity steps
	_apply_base(sv)   # the buildings on the base (Base): shield, hull, repair, hero, ability, drone, warnings, coins
	_apply_research(sv)   # the Research Lab (Research)
	_cd_levelling(sv, gs)   # COOLDOWNS FROM LEVELLING: the drone s pulse cut
	_mods_late()   # the twists numbers on the hero and the base (Promotion.MODS "fx")
	_ult_t = 0.0 if _base_perks.has("reactor") else 12.0   # Reactor Lv.5: the ability is ready from the start
	_pulse_setup()   # the Core Pulse, the base s own button
	_wing_id = String(gs.get("wing", ""))   # the wingmate (Heroes.wing)
	_ult_ups = int(gs.get("ability_ups", 0))   # ability upgrades bought (Heroes.ABILITY_UPS)
	_wing_ups = int(gs.get("wing_ups", 0))
	_live_ups = 0
	_wing_t = 25.0
	_ult_kind = ""
	# hero level perks (Heroes.MILESTONES, dev186): a twin every 6th shot, one bug pierced, bursts of 2
	_perk_twin = float(gs.get("twin_shot", 0.0)) > 0.0
	if float(gs.get("pierce1", 0.0)) > 0.0:
		pierce_level += 1
	if float(gs.get("burst2", 0.0)) > 0.0:
		burst_count = maxi(burst_count, 2)
	_pilot_xp_mult = gs.pilot_xp
	_move_mult = float(gs.get("speed", 1.0))
	if _rig_view:
		_rig_view.height = PILOT_HEIGHT * float(gs.get("scale", 1.0))   # bulky or small (his build)
	if gs.chill:
		frost_level = maxi(frost_level, 1)
	_chill_bonus = float(gs.get("chill_bonus", 0.0))
	# ASCEND, Epic and up: the hero flies in with his own card already at level 1
	if bool(gs.get("start_card", false)):
		_start_hero_card()
	_shot_n = 0
	weapon_id = gs.weapon
	# WEAPON MASTERY (Mastery): the steps bought for this weapon class
	_mastery_cls = Arsenal.key(String(gs.get("hero", "rook")), String(GearData.WEAPON_CLASS.get(weapon_id, "main")))   # per WEAPON: this hero s own (Arsenal)
	_shot_shape = Shots.shape_of(Heroes.style_of(String(gs.get("hero", "rook"))), String(GearData.WEAPON_CLASS.get(weapon_id, "main")))   # (a hero can fire another shape than the class default: Orbit s sniper round)
	_weapon_lv = int(gs.get("weapon_level", 1))
	_wpn_dirty = true   # rebuilt with the level in
	_stream_fx = Shots.stream_fx(_shot_key)
	_mastery = Mastery.bonus(sv, _mastery_cls)
	damage_mult *= 1.0 + float(_mastery.atk)
	fire_rate_mult *= 1.0 + float(_mastery.rate)
	_crit_rate += float(_mastery.crit)
	_crit_dmg += float(_mastery.crit_dmg)
	_mastery_pierce = int(_mastery.pierce_every)
	var chip_live: Dictionary = Chips.live(sv, String(gs.get("hero", "rook")), String(GearData.WEAPON_CLASS.get(weapon_id, "main")), _weapon_lv)   # the chips embedded in the weapon in hand (its shape and capstone are chips too)
	# the weapon's own LEVEL MILESTONES (WeaponSteps): every 5 levels, by class; Lv.30 by element
	_steps = WeaponSteps.bonus(String(GearData.WEAPON_CLASS.get(weapon_id, "main")), _shot_key, _weapon_lv, bool(chip_live.cap))
	damage_mult *= 1.0 + float(_steps.atk)
	fire_rate_mult *= 1.0 + float(_steps.rate)
	_crit_rate += float(_steps.crit)
	_crit_dmg += float(_steps.crit_dmg)
	Shots.stream_wide = float(_steps.stream_wide)
	_volley_n = 0
	_ice_patches.clear()
	_shard_q.clear()
	_chips = chip_live.chips
	_veteran_edge(gs)   # the Lv.95 milestone: his own chip, built in (LONGEVITY-MAP.md item 3c)
	_chip_special = bool(chip_live.special)
	_special_setup(sv, String(gs.get("hero", "rook")))   # his Specialty weapon, when earned
	_wpn_dirty = true
	weapon_form = int(chip_live.form)   # the shape chip in its slots (Chips)
	_hero_chips_setup(sv)   # HERO CHIPS (hero_chips.gd): the perks in his slots
	PilotSprite.style = gs.thruster
	game_speed = float(sv.get("game_speed", 1.0))
	auto_on = (bool(sv.get("auto_play", false)) and _auto_open()) or _preview   # the Try window flies itself
	_auto_hint = _auto_open() and not auto_on and not _preview and not bool(sv.get("auto_hinted", false)) and not sv.has("auto_play")   # ("auto_play" is written only by a tap on AUTO: an older save that has it found the button long ago; night round 2) the first fight with AUTO open: its ring breathes (first-30-minutes review: nobody noticed it)
	_lefty = bool(sv.get("left_hand", false))   # Settings: left-handed
	_haptics = bool(sv.get("haptics", true))            # Settings: the phone buzzes on hits
	_shake_mult = float(sv.get("shake", 1.0))            # Settings: screen shake full / less / off
	_dmg_numbers = bool(sv.get("dmg_numbers", true))     # Settings: damage numbers over bugs
	_auto_next = bool(sv.get("auto_next", false))        # Settings: go on to the next stage by itself
	if not _speeds().has(game_speed):
		game_speed = 1.0
	var plevel := Turrets.pilot_level(int(sv.get("pilot_xp", 0)))
	_talents = Talents.count(sv)
	# the drone sidekick flies along once the pilot is level 8 (Gear > Drone)
	_drone = DroneData.read(sv)
	if not DroneData.body_open(_drone, String(_drone.body), plevel):
		_drone.body = "scout"
	if plevel < int(DroneData.PODS[_drone.pod].unlock) and not DevTools.on:
		_drone.pod = "blaster"
	_drone_on = DroneData.open(sv)   # (by stage since the first-hour ladder, Unlocks "drone")
	_setup_support(sv)   # the second, support drone (needs a Hangar on the base)
	_drone_cd = 0.5
	_drone_beam = {}
	_took_damage = false
	_hp_lost = 0.0
	_parts_got = {}
	_stars_got = 0
	_hq_counted = false   # HERO QUESTS: this fight is counted once, at its end
	_hq_boss = false
	_hq_n = 0
	_poison_t = 0.0
	_thorn_reset()
	_gems_got = 0
	_kills_by = {}
	if stage == 1 and not _is_trial() and not _seen.has("tip_move"):   # the first fight ever: say how to play, once
		_seen.append("tip_move")
		_write_save({"seen_enemies": _seen})
		_move_tip = 7.0
	if run_mode:
		_run_begin()
	soldier_pos = Vector2(240, BASE_Y - 200.0)
	prev_soldier_x = soldier_pos.x
	prev_soldier_y = soldier_pos.y
	aim_target_id = -2
	_end_panel.visible = false
	_card_panel.visible = false
	picking = false
	paused = false
	if not _resume.is_empty():
		_resume_begin()   # an interrupted fight: its cards, levels, damage and wave back
	else:
		_resume_clear()
	_lesson = 1 if _lesson_due() else 0   # the ability lesson (stage 1, once a save)
	if _lesson == 1 and ResourceLoader.exists("res://icons/tutorial_hand.png"):
		_lesson_hand = load("res://icons/tutorial_hand.png")   # loaded now, not in the slowed moment
	EnemyRig.warm(waves)   # every enemy of this stage loaded now, under the veil (stage 7 stuttered as each new bug arrived, 2026-12-02)
	_start_wave()
	_maybe_brief()

# a crowd dial at this stage: nothing through stage 5, all of it from stage 15, and past stage 30 it keeps
# growing (CROWD_LATE: twice the dial by stage 60), except the health cut, which stops at the dial
static var CROWD_LATE := 20.0     # stages past 30 for the dial to double (a dial for the simulator: SIM_LATE); 17 tried in difficulty pass 2: stage 45 fell to 7 of 24
static var CROWD_FROM := 5.0      # no crowd through this stage (SIM_CROWD_FROM)
static var CROWD_FULL := 8.0      # all of it from this stage (SIM_CROWD_FULL); was 15: stages 6-9 were a walkover (REVIEW-difficulty-final.md)
# CROWD_EARLY (difficulty sweep, 2026-12-01): a second helping of the crowd on stages 6 to 19 only. A new player meets
# these stages far ahead on hero levels (Lv.15 at stage 6, Lv.20 from stage 9: the first Trial ascends him early) and
# they were a walkover. It climbs from stage 5 to stage 9, holds at 10, and fades to nothing at stage 18.
static var CROWD_EARLY := 0.9     # (SIM_CROWD_EARLY)
static var CROWD_WAVE0 := 0.4    # the share of the crowd in the first wave of a stage (SIM_CROWD_W0)
static var CROWD_WAVE_STEP := 0.1   # and what each later wave adds, up to all of it (SIM_CROWD_WSTEP)
# GENTLER STARTS FROM STAGE 10 (2026-12-02, after Rudy's evolution rule "main card full + partner once"): the old
# rule's free evolution at pick 3 carried the opening waves of every later stage. Now, from GENTLE_FROM on, the
# crowd builds slower (GENTLE_W0 of it in wave 1, +GENTLE_STEP a wave) and the first EARLY_PICKS picks cost
# EARLY_XP of their gem XP, so the hero has his build going before the full crowd arrives.
static var GENTLE_FROM := 10       # (SIM_GENTLE_FROM; 999 = off)
static var GENTLE_W0 := 0.15       # (SIM_GENTLE_W0)
static var GENTLE_STEP := 0.1      # (SIM_GENTLE_STEP) was 0.06: the crowd never reached full strength; now full from wave 10 (difficulty pass 2)
static var EARLY_PICKS := 6        # (SIM_EARLY_PICKS)
static var EARLY_XP := 0.4         # (SIM_EARLY_XP)
func _crowd_k(cs: float) -> float:   # the crowd dial at stage cs (before the boss and wave shares below)
	var k: float = clampf((cs - CROWD_FROM) / maxf(CROWD_FULL - CROWD_FROM, 1.0), 0.0, 1.0) + maxf(cs - 30.0, 0.0) / CROWD_LATE
	return k + CROWD_EARLY * minf(clampf((cs - 5.0) / 4.0, 0.0, 1.0), clampf((18.0 - cs) / 8.0, 0.0, 1.0))

func _crowd(v: float) -> float:
	if horde or (_is_trial() and bounty == "") or _preview:
		return 1.0
	var k: float = _crowd_k(float(stage))
	if heat > 0:   # HEAT: the crowd of its "like stage", never less than the stage's own
		k = maxf(k, _crowd_k(_heat_crowd_stage()))
	if stage % 10 == 0 and stage >= 20:   # a planet boss stage: the boss is the fight, the waves before her are a little thinner (CROWD_BOSS)
		k *= CROWD_BOSS
	if v < 1.0:   # fewer hit points: never below the dial itself
		k = minf(k, 1.0)
	# it builds over the first waves of a stage (CROWD_WAVE0 of it in wave 1, all of it from wave 7; was half and wave 4): no cards yet then
	var w0: float = GENTLE_W0 if stage >= GENTLE_FROM else CROWD_WAVE0
	var ws: float = GENTLE_STEP if stage >= GENTLE_FROM else CROWD_WAVE_STEP
	return lerpf(1.0, v, k * minf(1.0, w0 + ws * wave_index))

func _start_wave(forced: bool = false) -> void:
	_wave_t = -1.0   # WAVE TIMER (Rudy 2026-12-02): it starts once this wave has fully arrived
	_wave_armed = false
	_wave_t_max = _wave_timer_len()
	_bc_lock = 3 if _bcards.has("target_lock") else 0
	_rb_wave = 0   # ENEMY STYLES: REBUILD's count of Mites a wave (REB_WAVE)
	_wave_born = time_alive   # SPOTTERS: no circle in a wave's first SPOT_CALM s
	wave_queue.clear()
	if wave_index > 0 and wave_index < waves.size():
		Sfx.play("wave")
	if wave_index >= waves.size():
		return
	_checkpoint()   # RESUME AFTER A CRASH: where the fight stands as this wave starts
	if _aegis_heal and wave_index > 0 and not forced and pilot_hp < pilot_hp_max:
		pilot_hp = minf(pilot_hp + 25.0, pilot_hp_max)   # Aegis overcharged: a heal between waves
		_float_text(soldier_pos + Vector2(0, -40), "+25 HP", Color(1.0, 0.5, 0.6))
	if wave_index > 0 and not forced:   # (a wave pushed in by the timer was not cleared: no mend)
		_wave_patch()   # every cleared wave mends the shield a little
	_plan_runners()
	_plan_supply()
	# SPECIAL WAVES (WAVE_KINDS): now and then a wave comes with a twist of its own
	var prev_kind := _wave_kind
	_wave_kind = _wave_kind_for(wave_index)
	var wk: Dictionary = WAVE_KINDS.get(_wave_kind, {})
	_wave_hp = float(wk.get("hp", 1.0))
	_wave_speed = float(wk.get("speed", 1.0))
	if prev_kind == "gold" and not forced:   # the Gold Rush wave just cleared: its pile of coins (not when the timer pushed the next wave in over it: it was not cleared)
		for i in 8:
			gems.append({"pos": Vector2(FIELD_W * 0.5 + rng.randf_range(-90, 90), 200.0 + rng.randf_range(-20, 20)), "tier": 0, "coin": true, "life": 16.0,
				"value": (12.0 + 1.0 * stage) / 8.0, "vel": Vector2(rng.randf_range(-80, 80), rng.randf_range(-40, 60))})
	for entry in waves[wave_index]:
		var many: int = int(entry[1]) if _is_boss_id(String(entry[0])) else maxi(1, roundi(int(entry[1]) * float(wk.get("count", 1.0)) * _crowd(CROWD) * _heat_n()))
		for i in many:
			wave_queue.append(entry[0])
	wave_queue.shuffle()
	# the boss always comes last
	for bid in ["hive_mother", "queen", "wrecker", "caldera", "smelter", "monolith", "refractor", "stormheart", "tempest", "prime", "overseer", "thornwing"]:
		if not wave_queue.has(bid):
			continue
		wave_queue.erase(bid)
		# from planet 2 (stage 11) the boss comes in with the wave still arriving (a third of the way
		# through from planet 3, halfway on planet 2), so the wall has company (16 g)
		if stage >= 21:
			wave_queue.insert(wave_queue.size() / 3, bid)
		elif stage >= 11:
			wave_queue.insert(wave_queue.size() / 2, bid)
		else:
			wave_queue.append(bid)
	wave_spawn_t = 0.6 if wave_index == _fz_from else 0.12   # the next wave comes straight in (Rudy 2026-12-02: no pause between waves)
	_vanguard = roundi(wave_queue.size() * VANGUARD * clampf((stage - 30) / 20.0, 0.0, 1.0)) if not (horde or (_is_trial() and bounty == "") or _preview) else 0
	var wlines: Array = []   # the WAVE banner and the wave's kind are one announcement, two lines (_announce)
	if not _preview and wave_index == _fz_from:   # only the first: later waves flow on with no banner (Rudy 2026-12-02)
		wlines.append([Vector2(FIELD_W * 0.5, 160), "WAVE %d" % (wave_index + 1), Color(0.75, 0.97, 1.0)])
	if not wk.is_empty():
		wlines.append([Vector2(FIELD_W * 0.5, 190), "%s  ·  %s" % [String(wk.name), String(wk.text)], wk.col])
		Sfx.play("boss", 1.3)
	if not wlines.is_empty():
		_announce("wave", wlines)
	_sp_check()   # SET-PIECES: the hush, then the burst, in this one wave of this one stage

func _spawn(id: String, at: Vector2 = Vector2.INF) -> void:
	var e := _make_enemy(id, at if at != Vector2.INF else Vector2(rng.randf_range(40.0, FIELD_W - 40.0), 60.0))
	if at != Vector2.INF:   # part of a formation: it holds its place in the shape for a moment, then flies its own way
		e["form_t"] = _form_hold(id)   # (ENEMY STYLES: each family holds its shapes its own time; FORM_HOLD with them off)
	elif _rush_style(id) == "missile":   # ENEMY STYLES: a Dart comes in at a top corner, the sides taking turns
		_mis_side = -_mis_side
		e.pos = Vector2(MIS_CORNER.x if _mis_side < 0.0 else FIELD_W - MIS_CORNER.x, MIS_CORNER.y)
	# (ENEMY STYLES: the Hive pecks at home, from PICK_FROM_HOME at a small share on its own planet. On a later planet's
	# sky its Scouts are only leftovers easing out, and the habit stays home: none there. A sky that mixes families,
	# an Expedition, a rank or element trial, past MIX_ALL_FROM, keeps today's share.)
	var pick_from: int = PICK_FROM_HOME if STYLES else PICK_FROM
	var pick_share: float = PICK_SHARE_HOME if STYLES and stage < PICK_FROM else PICK_SHARE
	if STYLES and _sky_family() > 0:
		pick_share = 0.0
	if FAMILY_WAYS and not WAYS_OFF.has("hive") and id == "scout" and stage >= pick_from and not _preview and rng.randf() < pick_share:
		e["picker"] = true   # a Hive scout that will settle on the shield and pick at it (FAMILY WAYS)
	_brains_spawn(e, at == Vector2.INF)   # ENEMY BRAINS: a sidestepper, a shooter that leads its aim, a lone flanker
	_spot_spawn(e)   # SPOTTERS AND HOMING MISSILES: a shooter that puts down target circles, a Rivet Gun with a launcher
	if _bc_lock > 0 and not _is_boss_id(id) and id != "crate":   # base card (Radar): the first three of a wave are marked
		_bc_lock -= 1
		e["mark_t"] = 45.0
	if _is_boss_id(id):
		e.pos = Vector2(FIELD_W * 0.5, 40.0)
		# bosses last much longer (Rudy, dev209: a strong kit went straight through the Hive Mother):
		# BOSS_HP on every boss, more layers on the bar (_boss_layers)
		e.hp *= _boss_hp()   # (BOSS_HP; on a boss stage BOSS_STAGE_HP by the stage: a boss that dies in four seconds is not a boss)
		e.hp_max *= _boss_hp()
		# a younger, smaller Hive Mother: the zone-A mini-boss, or one arriving mid-stage
		if boss_rush:   # Boss Rush: the line says who is young; a pair is two small ones, one a side of the sky
			var small := BossRush.is_pair(wave_index)
			for rb in BossRush.round_bosses(wave_index):
				if String(rb[0]) == id and bool(rb[1]):
					small = true
			if small:
				e.mini = true
				e.hp *= MINI_HP
				e.hp_max *= MINI_HP
			if BossRush.is_pair(wave_index):
				e.hp *= BossRush.PAIR_HP
				e.hp_max *= BossRush.PAIR_HP
				var others := 0
				for o in enemies:
					if _is_boss(o):
						others += 1
				e["side"] = -1.0 if others == 0 else 1.0
				e.pos.x = FIELD_W * (0.5 + 0.24 * float(e.side))
		elif horde and not Horde.boss_at(stage, wave_index).is_empty():   # Horde: the young boss, then the grown one, of each family met
			if bool(Horde.boss_at(stage, wave_index)[1]):
				e.mini = true
				e.hp *= MINI_HP
				e.hp_max *= MINI_HP
		elif ((Runs.boss_mini(_run) or _run_kind() == "champ") if run_mode else (StageData.boss_kind(stage) == "mini" or wave_index < waves.size() - 1)):
			e.mini = true
			e.hp *= MINI_HP
			e.hp_max *= MINI_HP
		elif (run_mode or stage >= 10) and not horde:
			# the planet boss is a soft wall (Rudy, 16 g): half again as tough from stage 10, and she
			# fights with the last wave still arriving (dev198 sweep: nothing threatened the base)
			e.hp *= BOSS_WALL
			e.hp_max *= BOSS_WALL
		e.r = float(e.r) * (1.4 if e.get("mini", false) else 1.8)   # drawn much bigger now (dev108)
		_boss_bar_max = e.hp_max
		_boss_arrives(e)   # BOSS ENTRANCE AND DEFEAT: a planet boss makes an entrance, a mini-boss gets a short introduction
	enemies.append(e)
	_meet(id)   # (after she is on the field: a boss's entrance or a mini-boss's name stripe then holds her NEW ENEMY card back, _ann_busy; review of the fight-top queue: met first, a mini-boss's card showed over her own stripe)
	stat_peak = maxi(stat_peak, enemies.size())

# The first time a player meets a bug type, a small card says what it does.
func _meet(id: String) -> void:
	if _preview:
		return
	if _seen.has(id) or String(StageData.ENEMIES[id].get("intro", "")) == "":
		return
	_seen.append(id)
	_write_save({"seen_enemies": _seen})
	if run_mode or boss_rush or horde:   # a mode that meets enemies out of campaign order: counted as seen (the Collection), no card over the fight
		return
	_ann_intro({"id": id, "t": 0.0})   # (it waits its turn if a banner, another card or a boss entrance has the screen)

# The first time ever a variant shows up: the same small info card as a new enemy (Rudy, dev209:
# what it does, no "kill it first"; players work out the strategy). Waits its turn behind a card that is up (_announce).
func _meet_variant(v: String, bug: String) -> void:
	if _preview:
		return
	var key := "v_" + v
	if _seen.has(key):
		return
	_seen.append(key)
	_write_save({"seen_enemies": _seen})
	if run_mode or boss_rush or horde:
		return
	_ann_intro({"id": bug, "t": 0.0, "variant": v})

func _make_enemy(id: String, pos: Vector2, plain: bool = false) -> Dictionary:
	var def: Dictionary = StageData.ENEMIES[id]
	var e := {"id": next_enemy_id, "type": id, "pos": pos,
		"hp": float(def.hp) * _hp_mult() * (1.0 if StageData.is_boss(id) else _wave_hp * _crowd(CROWD_HP)), "hp_max": float(def.hp) * _hp_mult() * (1.0 if StageData.is_boss(id) else _wave_hp * _crowd(CROWD_HP)),
		"speed": float(def.speed) * StageData.speed_mult(stage) * _bug_speed * _wave_speed, "r": float(def.get("hit_size", def.size)) * 0.4, "ph": rng.randf() * TAU,   # (hit_size: a picture made bigger keeps its old hit circle)
		"state": "fly", "t": 0.0, "vel": Vector2.ZERO, "fire_t": rng.randf_range(1.0, 2.5), "lay_t": 3.0, "laying": 0.0,
		"dart_t": rng.randf_range(0.3, 1.0), "dart_vx": 0.0, "dodge_v": 0.0, "dodge_cd": 0.0, "feinted": false,
		"fam": StageData.family_of(id)}   # (ENEMY STYLES: its family, read per bug)
	next_enemy_id += 1
	if not plain:   # (a boss escort is a plain bug: no variant, no "new variant" card in a boss fight)
		_roll_variant(e)   # armoured / shielded / booster / healer, by stage (VARIANTS)
	return e

# ------------------------------------------------------------------ input

func _input(event: InputEvent) -> void:
	if _preview:
		return
	if paused or picking or game_over or stage_cleared or _outro_t >= 0.0:
		_ct = {}   # (CORE TAP: a touch held when a pick or the pause opened is not a tap any more)
		return
	_core_input(event)   # CORE TAP (LONGEVITY-MAP.md): a tap on the core fires the hero's move and the base layer
	# long-press tracking for the turret range ring (where the finger went down, how far it moved)
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
		_press = {"pos": event.position - Vector2(0, _safe_top), "t": time_alive, "moved": 0.0}
	elif (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.pressed:
		_press = {}
	elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and not _press.is_empty():
		_press.moved = float(_press.moved) + event.relative.length()
	if event is InputEventScreenTouch:
		if event.pressed and not dragging:
			dragging = true
			drag_id = event.index
			last_touch = event.position
		elif not event.pressed and event.index == drag_id:
			dragging = false
			drag_id = -1
	elif event is InputEventScreenDrag:
		if dragging and event.index == drag_id:
			_drag_by(event.position - last_touch)
			last_touch = event.position
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if not dragging:
			dragging = true
			last_touch = event.position
		else:
			_drag_by(event.position - last_touch)
			last_touch = event.position
	elif event is InputEventMouseButton and not event.pressed and dragging:
		dragging = false

func _ring_shape(c: Vector2, rx: float, ry: float, fill: Color, edge: Color) -> void:
	var pts := PackedVector2Array()
	for i in 49:
		var a := TAU * i / 48.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts.slice(0, 48), fill)
	draw_polyline(pts, edge, 1.2, true)

# How far the phone's gesture bar / navigation buttons reach up from the bottom, in game units (0 on a
# PC and on phones that keep the game above them). The mirror of SafeAreaMargin.top_inset.
var _safe_bot := 0.0
func _bottom_inset() -> float:
	if OS.has_environment("SAFE_TEST_BOT"):   # a pretend gesture bar, for captures on the PC
		return float(OS.get_environment("SAFE_TEST_BOT"))
	if not OS.has_feature("mobile"):
		return 0.0
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var win: Vector2i = DisplayServer.window_get_size()
	if win.y <= 0 or safe.size.y <= 0:
		return 0.0
	return clampf((win.y - safe.end.y) * get_viewport_rect().size.y / float(win.y), 0.0, 48.0)

func _drag_by(d: Vector2) -> void:
	d *= _move_mult   # his build: small = quick, bulky = slow
	soldier_pos.x = clampf(soldier_pos.x + d.x, 24.0, FIELD_W - 24.0)
	soldier_pos.y = clampf(soldier_pos.y + d.y, 110.0, BASE_Y - 40.0)

# ------------------------------------------------------------------ frame

func _process(delta: float) -> void:
	# the field starts below the phone's notch / camera cutout (the whole battle node is
	# moved down by _safe_top; the sky and the top bar's fill reach up behind the cutout)
	_safe_top = SafeAreaMargin.top_inset(get_viewport())
	var vp_h: float = get_viewport_rect().size.y - _safe_top
	var bot: float = _bottom_inset()   # the phone's gesture bar: the base and its Core Pulse button stay above it
	if absf(vp_h - FIELD_H) > 0.5 or absf(bot - _safe_bot) > 0.5:
		FIELD_H = vp_h
		_safe_bot = bot
		BASE_Y = FIELD_H - 14.0 - _safe_bot
	_hurt_edge_t = maxf(_hurt_edge_t - delta, 0.0)   # (in real time, so the killing hit's flash fades under the end card too)
	if paused or picking or game_over or stage_cleared:
		position = Vector2(0, _safe_top)
		queue_redraw()
		return
	_hud_bars_step(delta)
	delta *= game_speed
	if _lesson > 0 and _lesson < 4:
		delta = _lesson_step(delta)   # the ability lesson on stage 1: the world slows while it waits for the tap
	# hit feel: a big kill slows the world for a blink; hits shake the screen a little
	_shake_clock += delta   # (before the hitstop slows the world: a big hit's shake stays a shudder, not a slow sway)
	if hitstop > 0.0:
		hitstop -= delta
		delta *= 0.2
	shake = maxf(shake - delta * 3.5, 0.0)
	var sk := shake * shake * 5.0 * _shake_mult
	position = Vector2(0, _safe_top) + Vector2(sin(_shake_clock * 93.0), cos(_shake_clock * 71.0)) * sk
	time_alive += delta
	hit_t += delta
	if not _intro.is_empty():
		_intro.t += delta
		if _intro.t > 4.0:
			_intro = {}
	_ann_tick(delta)   # the fight's announcements take turns
	inv_t = maxf(inv_t - delta, 0.0)
	_od_t = maxf(_od_t - delta, 0.0)   # Overdrive (card) runs down
	_boss_flash = maxf(_boss_flash - delta * 2.5, 0.0)
	_aegis_flash = maxf(_aegis_flash - delta * 1.2, 0.0)
	var vy: float = (soldier_pos.y - prev_soldier_y) / maxf(delta, 0.001)
	prev_soldier_y = soldier_pos.y
	vy_smooth = lerpf(vy_smooth, vy, 1.0 - exp(-9.75 * delta))   # (= 0.15 a frame at 60 fps, the same feel at 30 or 120)
	_bc_tick(delta)
	_hevo_tick(delta)
	_hevo_tick2(delta)
	_hevo_tick3(delta)
	_hevo_tick4(delta)
	_evo_tick(delta)
	# no free regeneration any more: only the Shield Recharge card (2.5 s after the last hit)
	if _regen_every > 0.0 and pilot_hp > 0.0:   # Field Medic: a slow trickle of health, faster with each level
		_regen_t += delta
		if _regen_t >= _regen_every:
			_regen_t = 0.0
			if pilot_hp < pilot_hp_max:
				pilot_hp = minf(pilot_hp + pilot_hp_max * 0.01, pilot_hp_max)
				_float_text(soldier_pos + Vector2(0, -44), "+%d" % maxi(1, roundi(pilot_hp_max * 0.01)), Color(0.5, 1.0, 0.6))
	if hit_t > 2.5:
		if _shield_rate > 0.0:
			shield = minf(shield + shield_max * _shield_rate * delta, shield_max)
		if _hull_rate > 0.0:
			hull = minf(hull + hull_max * _hull_rate * delta, hull_max)
	_vacuum_t = maxf(_vacuum_t - delta, 0.0)
	if _outro_t >= 0.0:
		_update_outro(delta)
	else:
		if auto_on and not dragging:
			_auto_pilot(delta)
		_aim_and_fire(delta)
	_update_drone(delta)
	_ks_tick(delta)
	for z in zaps:
		z.life -= delta
	zaps = zaps.filter(func(z): return z.life > 0.0)
	if not _blinks.is_empty():
		for z in _blinks:
			z.life -= delta
		_blinks = _blinks.filter(func(z): return z.life > 0.0)
	_sp_tick(delta)   # SET-PIECES (the block at the end of this file)
	_spawn_step(delta)
	_update_runners(delta)
	_update_strikes(delta)
	_ways_tick(delta)   # FAMILY WAYS: wards, strikes, lava drops
	_brains_tick(delta)   # ENEMY BRAINS: packs and their leaders, plates, his motion for the smart shooters
	_thorn_tick(delta)   # the Thornwing's walls of poison drifting down (THORNWING block)
	_update_patches(delta)
	_update_special(delta)
	_hk_tick(delta)   # the second six: ghost-flame, timed abilities, the sun
	_update_supply(delta)
	_update_support(delta)
	_update_streak(delta)
	_move_tip = maxf(_move_tip - delta, 0.0)
	_update_ability(delta)
	_update_pulse(delta)
	_update_wing(delta)
	_update_bullets(delta)
	_update_fire_patches(delta)
	_update_enemies(delta)
	_update_gems(delta)
	if _preview:
		_range_step(delta)   # the Try window: targets on a range in place of waves
	_update_shards(delta)
	_step_effects(delta)
	_pilot_motion(delta)
	anim.update(_wanted_pose(), delta)
	# THE WAVE TIMER (Rudy 2026-12-02: "start the next wave while there's still enemies on screen... if you take a
	# long time to kill one wave, another wave starts"): once a wave has fully arrived a timer runs; when it runs
	# out the next wave comes even though bugs are left (never a boss wave: a boss keeps his entrance). Off on
	# stages 1-2 and in Horde, Boss Rush and Expeditions (_wave_timer_len). A thin bar under the wave counter.
	if _wave_t_max > 0.0 and wave_queue.is_empty() and not stage_cleared and _outro_t < 0.0 and not picking and _sp.is_empty():   # (never over a set-piece)
		if not _wave_armed:
			_wave_armed = true
			_wave_t = _wave_t_max
		elif _wave_t >= 0.0:
			_wave_t -= delta
			if _wave_t <= 0.0:
				_wave_t = -1.0
				if not enemies.is_empty() and wave_index + 1 < waves.size() and not _wave_has_boss(wave_index + 1):
					wave_index += 1
					_start_wave(true)
	if (pilot_hp <= 0.0 or hull <= 0.0) and _outro_t < 0.0 and not stage_cleared:   # (never once the stage is won: the closing flight is safe)
		_end_run(false)
	elif wave_queue.is_empty() and enemies.is_empty() and _lanes.is_empty() and _sp.is_empty() and not stage_cleared and _outro_t < 0.0 and not _preview:   # (SET-PIECES: the wave waits for its set-piece to end)
		wave_index += 1
		# (no pull between waves any more, Rudy 2026-12-02: "you should just keep on moving... and collect them"; the gems
		# fly in once, when the stage is won: _update_outro)
		if boss_rush:   # THE ENDLESS LADDER: the next boss (from the second lap, the next pair)
			waves.append(BossRush.wave(wave_index))
			_start_wave()
		elif horde:
			waves.append(Horde.wave(stage, wave_index))   # endless: the next wave is built as it comes
			_coins_f += 20.0 + 4.0 * (wave_index - _fz_from)   # a bounty per wave cleared (counted from the wave the run started at)
			coins_earned = int(_coins_f)
			_start_wave()
		elif wave_index >= waves.size():
			_outro_t = 0.0   # the stage ends with a short flight off the top (_update_outro)
			# STAGE WON: what the last enemies left in the air pops (a glob still falling cost the base after the win,
			# sweep 2026-12-02); nothing can hurt him or the base from here on (_hurt_pilot, _hurt_base)
			for eb in enemy_bullets:
				_burst(eb.pos, 5.0, Color(1.0, 0.6, 0.9), 2)
			enemy_bullets.clear()
			_thorn_walls.clear()
			_strikes.clear()
			_spots.clear()   # SPOTTERS: the circles go with the shots (review)
			_crate_due = -1.0   # (a supply crate still due does not drop over the winning flight)
		else:
			_start_wave()
	queue_redraw()

# FORMATIONS (Rudy 2026-11-18: bugs come down in formations, not at random, and from early on). A group is
# one kind of bug in one shape: a row, a V, a column, a staircase or an arc. Small at first (3 from stage 2),
# up to 7 late. They hold the shape for FORM_HOLD seconds, then each flies its own way.
static var FORMATIONS := true     # a dial for the simulator (SIM_FORM=0)
const FORM_HOLD := 1.8
const FORM_SPEED := 62.0          # the slowest a formation comes down, px a second
const FORM_GAP := 46.0
const FORM_SHAPES := ["row", "vee", "column", "stairs", "arc"]
var _form_last := ""

# FAMILY WAYS (Rudy 2026-11-27: "each enemy family behaves its own way"). First two:
#   THE HIVE picks at the base: some Scouts (PICK_SHARE, from stage PICK_FROM) do not crash into the shield.
#   They settle on it and peck: PICK_DMG every PICK_EVERY s, for as long as they live (five seconds of it
#   equals the 10 a crash does). At most PICK_MAX sit at once; the rest crash as before. So the hero has to
#   come DOWN and clear his own roof.
#   THE SENTINELS fly as an escort: a formation of Probes with a Gunner in the wave takes the Gunner in,
#   behind the point of a wedge, and holds the wedge ESCORT_HOLD seconds (a plain formation: FORM_HOLD).
static var FAMILY_WAYS: bool = OS.get_environment("SIM_WAYS") != "0"   # a dial for the simulator
static var WAYS_OFF: PackedStringArray = OS.get_environment("SIM_WAYS_OFF").split(",", false)   # (simulator: SIM_WAYS_OFF=hive,scrap leaves those families plain, to weigh one habit alone)
const PICK_FROM := 11    # (was 3: no family habit on the first planet)
const PICK_SHARE := 0.4
const PICK_MAX := 3
const PICK_GAP := 20.0     # how far outside the shield line it settles
const PICK_EVERY := 0.8
const PICK_DMG := 1.2    # (1.6 until 2026-11-30, when pickers first really sat: with the drop for the roof that cost stage 13)
const PICK_STAY := 8.0    # seconds a picker stays before it lets go by itself
const PICK_DIVE_Y := 0.3   # how far down the sky a picker starts its drop
const PICK_DIVE := 0.8     # the extra pace of the drop, in cruising speeds
const ESCORT_HOLD := 3.2

# a picker's turn: true once it has settled (it then stays put and pecks)
func _pick_step(e: Dictionary, centre: Vector2, delta: float) -> bool:
	if not e.has("pick_at"):
		if not Backdrop.inside_field(centre, DOME_RX + PICK_GAP, DOME_RY + PICK_GAP, e.pos):
			# past PICK_DIVE_Y of the sky it stops darting about and drops for the roof (2026-11-30: at its
			# cruising pace 3 to 5 a stage ever landed, and those died before the first peck)
			if e.pos.y > FIELD_H * PICK_DIVE_Y and float(e.get("form_t", 0.0)) <= 0.0 and float(e.get("freeze_t", 0.0)) <= 0.0:
				e.pos.y += float(e.speed) * PICK_DIVE * (1.0 - float(e.get("slow", 0.0)) if float(e.get("slow_t", 0.0)) > 0.0 else 1.0) * delta
			return false
		var sitting := 0
		for o in enemies:
			if o.has("pick_at") and float(o.hp) > 0.0:
				sitting += 1
		if sitting >= PICK_MAX:
			e.erase("picker")   # no room on the roof: this one crashes like any Scout
			return false
		_ways_count("pickers")
		e["pick_at"] = e.pos
		e["pick_t"] = PICK_EVERY
		e["form_t"] = 0.0
		return true
	if float(e.get("freeze_t", 0.0)) > 0.0:
		return true   # frozen solid: it stays seated and still, does not peck, and its stay does not run
	var peck: float = absf(sin(e.t * 7.5))
	e.pos = Vector2(e.pick_at) + Vector2(sin(e.t * 3.1 + float(e.ph)) * 3.0, peck * 5.0)   # it bobs down onto the shield
	e.pick_t = float(e.pick_t) - delta
	e["pick_left"] = float(e.get("pick_left", PICK_STAY)) - delta
	if float(e.pick_left) <= 0.0:   # it has had its fill: it lets go and is gone (so a picker nobody answers costs two crashes, never the whole shield)
		_burst(Vector2(e.pos), 8.0, Color(0.6, 0.9, 0.5), 5)
		e.pos = Vector2(FIELD_W * 0.5, FIELD_H + 400.0)
		e.erase("picker")
		return false
	if e.pick_t <= 0.0:
		e.pick_t = PICK_EVERY
		_ways_count("pecks")
		_ks_spike(e, false)   # the Research Tree: Spiked Dome
		_hurt_base(PICK_DMG, true)
		var to_c: Vector2 = (centre - Vector2(e.pick_at)).normalized()
		_burst(Vector2(e.pick_at) + to_c * (PICK_GAP * 0.7), 7.0, Color(0.35, 0.92, 1.0) if shield > 0.0 else Color(1.0, 0.6, 0.3), 4)
	return true

# FAMILY WAYS, the other four (2026-11-30). One readable habit a family, none before stage WAYS_FROM, none
# in the Try window, all off with SIM_WAYS=0. Each is shown by motion or light, never by text.
#   SCRAP salvages: a Mite, Rivet Gun or Dart sometimes leaves a Junk Bolt when it dies (a Hulk always did).
#     A Junk Bolt near a living machine is PULLED to it along a thin weld line and bolted on: the machine is
#     mended and plated (up to SALV_TOP times its health). Answer: shoot the bolt on its way. (With ENEMY STYLES on,
#     as in the game, this is REBUILD instead: the bolt goes to a Hulk or the Salvage Queen and becomes a Mite.)
#   MAGMA drips: a Spitfire (always) or a Cinder Fly (DRIP_SHARE of them) that dies lets one drop of lava fall straight down
#     from where it was. It can be shot like any small shot and does nothing to the base. Answer: do not sit
#     under what you just killed.
#   CRYSTAL wards: a living Geode joins itself by lines of light to the Slivers, Lancers and Daggers near it;
#     a warded crystal takes WARD_KEEP of a hit. Answer: break the Geode first (it is never warded itself).
#   PLASMA strikes: a Nimbus stops, a thin flickering line drops from it to the base line, and after
#     BOLT_WARN seconds lightning comes straight down that line. It hurts only the hero. Answer: step aside.
const WAYS_FROM := 11
const SALV_SHARE := 0.1     # how often a small machine leaves a Junk Bolt
const SALV_R := 170.0       # how far a machine reaches for one
const SALV_PULL := 150.0
const SALV_MEND := 0.35     # of its full health, bolted on
const SALV_TOP := 1.25      # plated: never more than this many times its full health
const DRIP_SHARE := 0.15    # of Cinder Flies (every Spitfire drips)
const DRIP_SPEED := 150.0
const DRIP_DMG := 15.0
const WARD_R := 120.0
const WARD_KEEP := 0.75     # the share of a hit a warded crystal takes (0.65 before one family a planet made whole skies of crystal)
const BOLT_EVERY := 5.5
const BOLT_WARN := 0.9
const BOLT_HALF := 18.0     # half the width of the strike
const BOLT_DMG := 15.0
var _ways_n := {}           # counters for the test player: how often each habit happened
var _way_lines: Array = []  # [from, to, kind] drawn this frame: "weld", "ward"

func _ways() -> bool:
	return FAMILY_WAYS and not _preview and stage >= WAYS_FROM

func _ways_count(k: String) -> void:
	_ways_n[k] = int(_ways_n.get(k, 0)) + 1

# The autopilot (and the test player) answers Hive pickers the way a person would: it comes DOWN, under the
# shield line, where its straight-up fire can reach the roof, and goes back up when the roof is clear.
var _dip_home := -1.0
func _ways_dip(delta: float) -> void:
	var sitting := false
	if FAMILY_WAYS:
		for e in enemies:
			if e.has("pick_at") and float(e.hp) > 0.0:
				sitting = true
				break
	if not sitting and _dip_home < 0.0:
		return
	if sitting and _dip_home < 0.0:
		_dip_home = soldier_pos.y
	var want: float = (BASE_Y - 44.0) if sitting else _dip_home
	var step: float = 260.0 * delta
	if absf(want - soldier_pos.y) <= step + 0.5:
		if not sitting:
			_dip_home = -1.0
		return
	soldier_pos.y = move_toward(soldier_pos.y, want, step)

# once a frame: the Geodes' wards, the Nimbus clocks, lava drops that reach the shield
func _ways_tick(delta: float) -> void:
	if auto_on and not dragging and _outro_t < 0.0:
		_ways_dip(delta)
	_way_lines.clear()
	if not _ways():
		return
	var centre := Vector2(FIELD_W / 2, BASE_Y)
	_rb_n = 0   # ENEMY STYLES: the machines rebuilding right now (REB_AT_ONCE), counted in this loop
	for e in enemies:
		if float(e.get("ward_t", 0.0)) > 0.0:
			e.ward_t = float(e.ward_t) - delta
		if float(e.get("rb_t", 0.0)) > 0.0 and float(e.hp) > 0.0:
			_rb_n += 1
		match String(e.type):
			"geode":
				if float(e.hp) <= 0.0 or e.pos.y < 30.0 or WAYS_OFF.has("crystal"):
					continue
				for o in enemies:
					var ot := String(o.type)
					if (ot == "sliver" or ot == "lancer" or ot == "spike") and float(o.hp) > 0.0 and Vector2(o.pos).distance_to(e.pos) < WARD_R:
						if float(o.get("ward_t", 0.0)) <= 0.0:
							_ways_count("wards")
						o["ward_t"] = 0.2
						_way_lines.append([Vector2(e.pos), Vector2(o.pos), "ward", float(o.r)])
			"nimbus":
				if float(e.get("freeze_t", 0.0)) > 0.0 or _hk_blind(e) or float(e.hp) <= 0.0 or WAYS_OFF.has("plasma"):
					continue
				if float(e.get("bolt_w", 0.0)) > 0.0:
					e.bolt_w = float(e.bolt_w) - delta
					if float(e.bolt_w) <= 0.0:
						_ways_strike(e)
				elif e.pos.y > 70.0 and e.pos.y < soldier_pos.y - 90.0:
					e["bolt_t"] = float(e.get("bolt_t", rng.randf_range(1.2, 2.6))) - delta
					if float(e.bolt_t) <= 0.0:
						e.bolt_t = BOLT_EVERY * rng.randf_range(0.85, 1.15)
						e["bolt_w"] = BOLT_WARN
						Sfx.play("spit", 1.5)
	var keep: Array = []
	for eb in enemy_bullets:   # a lava drop goes out on the shield: it is the hero's problem, not the base's
		if eb.get("drip", false) and Backdrop.inside_field(centre, DOME_RX + 22.0, DOME_RY + 22.0, eb.pos):
			sparks.append({"pos": Vector2(eb.pos), "vel": Vector2(rng.randf_range(-40, 40), -50.0), "life": 0.3, "col": Color(1.0, 0.55, 0.2)})
			continue
		keep.append(eb)
	if keep.size() != enemy_bullets.size():
		enemy_bullets = keep

func _ways_strike(e: Dictionary) -> void:
	_ways_count("strikes")
	var a := Vector2(e.pos) + Vector2(0.0, float(e.r) * 0.6)
	var b := Vector2(e.pos.x, BASE_Y - DOME_RY - 8.0)
	var yel := Color(1.0, 0.92, 0.35)
	zaps.append({"a": a, "b": b, "life": 0.28, "seed": rng.randf() * 100.0, "col": yel})
	zaps.append({"a": a, "b": b, "life": 0.2, "seed": rng.randf() * 100.0, "col": Color(1.0, 1.0, 0.85)})
	_fx_add("impact", b, 34.0, 0.25, rng.randf() * TAU, 1.6, yel)
	shake = maxf(shake, 0.2)
	if absf(soldier_pos.x - a.x) < BOLT_HALF and soldier_pos.y > a.y:
		if inv_t <= 0.0:
			_ways_count("strike_hits")
		_hurt_pilot(BOLT_DMG)

# one bug's turn, after its own move: a charging Nimbus holds still, a Junk Bolt is pulled to a machine
func _ways_move(e: Dictionary, prev: Vector2, delta: float) -> void:
	if not _ways():
		return
	if float(e.get("bolt_w", 0.0)) > 0.0:
		e.pos = prev
		return
	if e.has("rb_t"):   # ENEMY STYLES: a machine rebuilding a Mite (REBUILD, the Scrap block)
		_rebuild_step(e, prev, delta)
	if String(e.type) != "bolt" or e.state == "hatch" or e.t < 0.35 or float(e.hp) <= 0.0 or WAYS_OFF.has("scrap"):
		return
	if _style_on("rebuild"):   # ENEMY STYLES: REBUILD in place of "mend and plate up": a bolt goes only to a Hulk or the Queen, and becomes a Mite
		_bolt_rebuild(e, delta)
		return
	var best = null
	var bs := 1e9
	for o in enemies:
		if not StageData.SCRAP.has(String(o.type)) or String(o.type) == "bolt" or _is_boss(o) or float(o.hp) <= 0.0 or o.pos.y < 20.0:
			continue
		if float(o.hp) >= float(o.hp_max) * SALV_TOP - 0.01:
			continue
		var d: float = Vector2(o.pos).distance_to(e.pos)
		var s: float = d + 120.0 * float(o.hp) / maxf(float(o.hp_max), 0.01)   # the most broken one first, then the nearest
		if d < SALV_R and s < bs:
			bs = s
			best = o
	if best == null:
		return
	var to: Vector2 = Vector2(best.pos) - Vector2(e.pos)
	if to.length() < float(best.r) + 6.0:
		_ways_count("salvages")
		best.hp = minf(float(best.hp) + SALV_MEND * float(best.hp_max), float(best.hp_max) * SALV_TOP)
		best["hit_t"] = HIT_FLINCH_T   # it jolts as the plate goes on
		_fx_add("spark", Vector2(best.pos), 34.0, 0.3, rng.randf() * TAU, 1.6, Color(1.0, 0.85, 0.35))
		for k in 6:
			sparks.append({"pos": Vector2(best.pos), "vel": Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(40, 110), "life": 0.35, "col": Color(1.0, 0.8, 0.3)})
		e.pos = Vector2(FIELD_W * 0.5, FIELD_H + 400.0)   # used up: it leaves the field without a kill
		return
	e.pos = Vector2(e.pos) + to.normalized() * SALV_PULL * delta
	_way_lines.append([Vector2(e.pos), Vector2(best.pos), "weld", 0.0])

# a bug has died
func _ways_kill(e: Dictionary) -> void:
	if not _ways():
		return
	var id := String(e.type)
	if (id == "mite" or id == "rivet" or id == "dart") and not e.has("rebuilt") and rng.randf() < SALV_SHARE and not WAYS_OFF.has("scrap"):   # (ENEMY STYLES: a rebuilt Mite never leaves a bolt)
		_ways_count("wrecks")
		var pod := _make_enemy("bolt", e.pos)
		pod.vel = Vector2(rng.randf_range(-50.0, 50.0), rng.randf_range(-60.0, -30.0))
		spawned.append(pod)
	elif ((id == "cinder" and rng.randf() < DRIP_SHARE) or id == "spitfire") and not WAYS_OFF.has("magma"):
		if e.pos.y < BASE_Y - DOME_RY - 60.0:
			_ways_count("drips")
			enemy_bullets.append({"pos": Vector2(e.pos), "vel": Vector2(0.0, DRIP_SPEED), "kind": "lava", "ph": rng.randf() * TAU, "drip": true, "dmg": DRIP_DMG})

# a warded crystal takes part of a hit; the rest glances off its facets
func _ways_dmg(e: Dictionary, dmg: float) -> float:
	if float(e.get("ward_t", 0.0)) <= 0.0 or not FAMILY_WAYS:
		return dmg
	_ways_count("ward_hits")
	if float(e.get("ward_fx", 0.0)) < time_alive:
		e["ward_fx"] = time_alive + 0.15
		_fx_add("impact", Vector2(e.pos) + Vector2(0.0, float(e.r) * 0.7), 18.0, 0.16, rng.randf() * TAU, 1.5, Color(1.0, 0.6, 0.95))
	return dmg * WARD_KEEP

# for the autopilot and the test players: how far he (at p, t seconds from now) is from a strike about to land
func _ways_threat(p: Vector2, _t: float) -> float:
	var worst := 9999.0
	if not FAMILY_WAYS:
		return worst
	for e in enemies:
		if float(e.get("bolt_w", 0.0)) > 0.0 and e.pos.y < p.y:
			worst = minf(worst, absf(p.x - float(e.pos.x)) - BOLT_HALF + 12.0)
	return worst

# captures (tools/dev/capture.gd CAP_CALL="_dbg_ways|scrap"): one family's habit staged in the middle of the sky
func _dbg_ways(which: String) -> void:
	wave_spawn_t = 99.0
	enemies.clear()
	var tough := func(id: String, at: Vector2, hurt: float = 1.0) -> Dictionary:
		var e := _make_enemy(id, at)
		e.erase("variant")
		e.hp_max = 9999.0
		e.hp = 9999.0 * hurt
		enemies.append(e)
		return e
	match which:
		"hive":
			for i in 3:
				var p: Dictionary = tough.call("scout", Vector2(130.0 + 110.0 * i, BASE_Y - DOME_RY - 60.0))
				p["picker"] = true
		"scrap":
			tough.call("mite", Vector2(150, 440), 0.3)
			tough.call("rivet", Vector2(340, 430), 0.3)
			if STYLES:   # ENEMY STYLES: the bolts go to a Hulk now (REBUILD), and become Mites
				tough.call("hulk", Vector2(240, 470))
			for i in 4:
				var jb := _make_enemy("bolt", Vector2(60.0 + 120.0 * i, 530.0 + 20.0 * (i % 2)))
				jb.t = 0.4
				enemies.append(jb)
		"magma":
			for i in 4:
				var c := _make_enemy("spitfire", Vector2(110.0 + 85.0 * i, 190.0 + 55.0 * (i % 2)))
				c.hp = 0.0
				enemies.append(c)
		"crystal":
			tough.call("geode", Vector2(240, 450))
			tough.call("sliver", Vector2(140, 420))
			tough.call("sliver", Vector2(335, 425))
			tough.call("lancer", Vector2(175, 525))
			tough.call("spike", Vector2(315, 520))
			tough.call("sliver", Vector2(440, 215))   # too far: not warded
		"plasma":
			for i in 2:
				var n: Dictionary = tough.call("nimbus", Vector2(soldier_pos.x + (-120.0 if i == 0 else 6.0), 230.0 + 50.0 * i))
				n["bolt_t"] = 0.15 + 0.5 * i
		"sentinel":
			for i in 5:
				wave_queue.push_front("probe")
			wave_queue.append("gunner")
			_spawn_formation()
	_ann_reset()   # no new-enemy card over the picture

# ENEMY STYLES captures (step 5 of ENEMY-VARIETY-PLAN.md; tools/dev/styles_capture.gd SC_WHICH=<which>): each new move
# staged in the sky so a run of pictures shows it. The bugs are made tough (they are not shot down mid-move).
# stinger, lob, clutch, mite, rebuild, burst, dart, queen, lancet; "sky" stages nothing (a real fight's sky).
func _dbg_styles(which: String) -> void:
	wave_spawn_t = 99.0
	enemies.clear()
	enemy_bullets.clear()
	var tough := func(id: String, at: Vector2) -> Dictionary:
		var e := _make_enemy(id, at)
		e.erase("variant")
		e.hp_max = 9999.0
		e.hp = 9999.0
		enemies.append(e)
		return e
	match which:
		"stinger":   # just above the lock height: they reach it and start their stops and darts
			for i in 3:
				var d: Dictionary = tough.call("diver", Vector2(110.0 + 130.0 * i, FIELD_H * 0.24 - 6.0 - 26.0 * i))
				d["lock_y"] = 0.24
		"lob":   # Spitters at their height, about to spit
			for i in 3:
				var s: Dictionary = tough.call("spitter", Vector2(100.0 + 140.0 * i, FIELD_H * 0.3))
				s.t = 10.0
				s.fire_t = 0.3 + 0.35 * i
		"clutch":   # the Hive Mother's clutches, dropped from where she would hang
			var her := {"type": "hive_mother", "pos": Vector2(170.0, 230.0)}
			_clutch_drop(her, 3, enemies)
			her.pos = Vector2(320.0, 200.0)
			_clutch_drop(her, 4, enemies)
			enemies[1].t = 1.2   # (the second one nearer its hatch)
		"mite":   # Mites on their legs, two of them leaving a held line (sideways first)
			for i in 5:
				var m: Dictionary = tough.call("mite", Vector2(80.0 + 80.0 * i, 260.0 + 40.0 * (i % 2)))
				if i < 2:
					m["form_t"] = 0.0
		"rebuild":   # a Hulk already rebuilding, another one pulling a bolt in
			var h1: Dictionary = tough.call("hulk", Vector2(150.0, 380.0))
			h1.t = 10.0
			_rebuild_start(h1)
			var h2: Dictionary = tough.call("hulk", Vector2(340.0, 330.0))
			h2.t = 10.0
			var jb := _make_enemy("bolt", Vector2(400.0, 470.0))
			jb.t = 0.4
			enemies.append(jb)
		"burst":   # Rivet Guns at their height, about to fire
			for i in 3:
				var r: Dictionary = tough.call("rivet", Vector2(100.0 + 140.0 * i, FIELD_H * 0.3))
				r.t = 10.0
				r.fire_t = 0.25 + 0.4 * i
		"dart":   # two Darts from their corners
			for i in 2:
				_spawn("dart")
			for e in enemies:
				e.hp_max = 9999.0
				e.hp = 9999.0
		"queen":   # the Salvage Queen on her rail, at a stop, two bolts in her reach
			_spawn("queen")
			var q: Dictionary = enemies[-1]
			q.erase("enter")
			q.arrived = true
			q.pos = Vector2(FIELD_W * float(CRANE_X[0]) + 1.0, 190.0)
			q.hp = q.hp_max
			q["cr_to"] = FIELD_W * float(CRANE_X[1])   # (at the left end of her rail, at a stop)
			q["cr_stop"] = CRANE_STOP
			q["cr_n"] = 0
			for i in 2:
				var jq := _make_enemy("bolt", Vector2(q.pos) + Vector2(90.0 + 50.0 * i, 140.0 + 30.0 * i))
				jq.t = 0.4
				enemies.append(jq)
		"lancet":   # Sentinel Lancets just above the lock height: today's red line and dive (the Sentinel's alone)
			for i in 3:
				var l: Dictionary = tough.call("lancet", Vector2(130.0 + 110.0 * i, FIELD_H * 0.24 - 8.0))
				l["lock_y"] = 0.24
	_ann_reset()

func _draw_ways() -> void:   # on the light layer
	for l in _way_lines:
		var a: Vector2 = l[0]
		var b: Vector2 = l[1]
		if String(l[2]) == "ward":
			var pul: float = 0.55 + 0.25 * sin(time_alive * 6.0 + a.x * 0.05)
			_fx.draw_line(a, b, Color(0.85, 0.5, 1.0, pul), 3.0, true)
			_fx.draw_line(a, b, Color(1.0, 0.85, 1.0, pul), 1.2, true)
			var r: float = float(l[3]) * 1.35
			_fx.draw_polyline(PackedVector2Array([b + Vector2(0, -r), b + Vector2(r * 0.8, 0), b + Vector2(0, r), b + Vector2(-r * 0.8, 0), b + Vector2(0, -r)]), Color(1.0, 0.65, 0.95, 0.75 * pul), 1.5, true)
		else:
			var n: Vector2 = (b - a).orthogonal().normalized() * sin(time_alive * 30.0) * 2.0
			_fx.draw_polyline(PackedVector2Array([a, a.lerp(b, 0.5) + n, b]), Color(1.0, 0.8, 0.3, 0.8), 1.5, true)
	for e in enemies:   # a Nimbus about to strike: the line the lightning will take
		var w: float = float(e.get("bolt_w", 0.0))
		if w <= 0.0:
			continue
		var k: float = 1.0 - w / BOLT_WARN
		var x: float = e.pos.x
		var y0: float = e.pos.y + float(e.r) * 0.6
		var y1: float = BASE_Y - DOME_RY - 8.0
		var flick: float = 0.5 + 0.5 * sin(time_alive * (26.0 + 30.0 * k))
		var y := y0
		while y < y1:   # a dashed line that fills in as the strike nears
			_fx.draw_line(Vector2(x, y), Vector2(x, minf(y + 6.0 + 10.0 * k, y1)), Color(1.0, 0.92, 0.35, (0.3 + 0.6 * k) * (0.6 + 0.4 * flick)), 1.5 + 1.5 * k, true)
			y += 18.0
		_fx.draw_arc(Vector2(e.pos), float(e.r) * (1.5 - 0.3 * k), 0.0, TAU, 24, Color(1.0, 0.95, 0.5, 0.35 + 0.5 * k * flick), 1.5, true)

# ENEMY BRAINS (Rudy 2026-12-02: enemies should not just "come down, get shot, die"; they think a little outside
# the box in how they move and shoot, without being super hard). The hero fires STRAIGHT UP, so a smart bug is
# one that leaves his firing column. Five habits, none before stage 11, none in the Try window, each one met a
# few stages after the last and growing a little with the stage (_brain_p), each shown by motion or light,
# never by text. Simulator: SIM_BRAINS=0 all off, SIM_BRAINS_OFF=sidestep,flank,leader,aim,bearer some off,
# SIM_BRAIN_SHARE=0.5 every share halved. The "ways:" line of the simulator counts them ("b_..." keys).
#   SIDESTEP: some small bugs, hit, lean one way for a blink and dash sideways out of his column; a cooldown and
#     at most SS_MAX dashes a life. Answer: follow it (it cannot do it again for a while).
#   FLANK: some formations come in from an upper side of the sky, one after another on one curve (never below
#     FLANK_LOW of the sky: never near the base or the hero), then fly their own way. Answer: meet them high.
#   LEADER: some formations have a leader (a soft gold halo and a small crest) at the back; while it lives the
#     pack holds its shape (up to LEADER_HOLD s). Kill it and the pack scatters and is dazed (slow, little
#     circling sparks) for SCATTER_T s. Answer: shoot past the front to the leader.
#   AIM: some shooters lead their aim: a small reticle opens where he WILL be just before they fire. Answer:
#     change direction (zig-zag), or stand still.
#   BEARER: in some formations the front bug carries a plate under it that stops bolts from below over
#     BEARER_HALF either side (it shields the ones behind it) until it has soaked BEARER_PLATE of the bug's
#     health. Answer: move to the side and shoot round it (or break it).
static var BRAINS: bool = OS.get_environment("SIM_BRAINS") != "0"
static var BRAINS_OFF: PackedStringArray = OS.get_environment("SIM_BRAINS_OFF").split(",", false)
static var BRAIN_SHARE: float = float(OS.get_environment("SIM_BRAIN_SHARE")) if OS.get_environment("SIM_BRAIN_SHARE") != "" else 1.0
const SS_FROM := 11
static var SS_SHARE := 0.3          # of the small bugs that can (SS_KINDS)
const SS_KINDS := ["scout", "drifter", "mite", "cinder", "sliver", "mote", "probe"]
const SS_LEAN := 0.22               # the lean before the dash (the tell)
const SS_DASH := 300.0              # px a second at the start of the dash (about 50 px in all)
const SS_CD := 3.0
const SS_MAX := 2
const FLANK_FROM := 13
static var FLANK_SHARE := 0.22      # of formations of the kinds that fly free (flit, scurve, blink)
const FLANK_LOW := 0.32             # the curve ends this far down the sky, never lower
const FLANK_PACE := 1.5             # in cruising speeds, along the curve
const FLANK_GAP := 56.0             # px between two of one formation along the curve (so the line never bunches)
const LEADER_FROM := 16
static var LEADER_SHARE := 0.35     # of formations of three or more
const LEADER_HOLD := 3.2           # a little past FORM_HOLD: the shape holds a moment longer, the kind soon flies its own way
const LEADER_LOW := 0.4            # and never held below this share of the sky
const SCATTER_T := 1.4
const SCATTER_SLOW := 0.45          # the share of its move a dazed bug makes
const AIM_FROM := 19
static var AIM_SHARE := 0.35        # of shooters (hover)
const AIM_LEAD := 0.85              # how much of his motion it leads
const AIM_WARN := 0.45              # how long before the shot the reticle shows
const BEARER_FROM := 23
static var BEARER_SHARE := 0.25     # of formations of three or more without a leader
const BEARER_HALF := 34.0
const BEARER_PLATE := 1.0           # of its own health, what the plate soaks
var _hero_v := Vector2.ZERO          # his motion, smoothed (for a shooter that leads its aim)
var _hero_prev := Vector2.INF
var _plates := 0                     # bearers with a plate this frame (the bolt loop skips the test when 0)
var _plated: Array = []              # those bearers (the bolt test loops over this short list, not every bug)

func _brain_p(kind: String, from: int, share: float) -> float:
	if not BRAINS or _preview or stage < from or BRAINS_OFF.has(kind):
		return 0.0
	return share * BRAIN_SHARE * clampf(0.5 + 0.5 * float(stage - from) / 12.0, 0.5, 1.0)

func _brain_roll(kind: String, from: int, share: float) -> bool:
	var p := _brain_p(kind, from, share)
	return p > 0.0 and rng.randf() < p   # (no roll at all when off: the dice of a fight stay as they were)

# a bug has just been made (_spawn). alone: not part of a formation
func _brains_spawn(e: Dictionary, alone: bool) -> void:
	var id := String(e.type)
	if StageData.is_boss(id) or id == "crate" or e.has("picker"):
		return
	var mv := String(StageData.ENEMIES[id].move)
	var fam: int = _fam(e)   # (ENEMY STYLES: each family rolls only its own brains, FAM_BRAINS)
	if SS_KINDS.has(id) and _fam_brain(fam, "sidestep") and _brain_roll("sidestep", SS_FROM, SS_SHARE):
		e["sidestep"] = true
	if mv == "hover" and _fam_brain(fam, "aim") and _brain_roll("aim", AIM_FROM, AIM_SHARE):
		e["aim_lead"] = true
	if alone and (mv == "flit" or mv == "scurve" or mv == "blink") and _fam_brain(fam, "flank") and _brain_roll("flank", FLANK_FROM, FLANK_SHARE):
		var side: float = -1.0 if rng.randf() < 0.5 else 1.0
		_ways_count("b_flank")
		_flank_start(e, side, rng.randf_range(80.0, 98.0), FIELD_W * (0.5 - 0.12 * side) + rng.randf_range(-30.0, 30.0), 0.0)

# a formation has just been made (_spawn_formation): it may flank, have a leader or a bearer
func _brains_formation(members: Array, half: float) -> void:
	if members.size() < 2:
		return
	var id := String(members[0].type)
	var mv := String(StageData.ENEMIES[id].move)
	var fam: int = _fam(members[0])
	var mid := 0.0
	for m in members:
		mid += float(m.pos.x)
	mid /= float(members.size())
	if (mv == "flit" or mv == "scurve" or mv == "blink") and _fam_brain(fam, "flank") and _brain_roll("flank", FLANK_FROM, FLANK_SHARE):
		_ways_count("b_flank")
		var side: float = half if half != 0.0 else (-1.0 if rng.randf() < 0.5 else 1.0)
		var y0: float = rng.randf_range(80.0, 98.0)
		var tx: float = FIELD_W * (0.5 - 0.12 * side) + rng.randf_range(-25.0, 25.0)
		var order: Array = members.duplicate()
		order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.pos.y) > float(b.pos.y))
		var k := 0
		if STYLES and fam == 3:   # ENEMY STYLES: Crystal flanks from BOTH sides at once, each half the mirror of the other
			var per: int = (order.size() + 1) / 2
			for m in order:
				var sd: float = side if k % 2 == 0 else -side
				var j: int = k / 2
				var mx: float = tx if sd == side else FIELD_W - tx
				_flank_start(m, sd, y0, mx + (float(j) - float(per - 1) * 0.5) * FORM_GAP * -sd, maxf(FLANK_GAP, float(m.r) * 4.5) * j / maxf(float(m.speed) * FLANK_PACE, 1.0))
				k += 1
			return
		for m in order:
			_flank_start(m, side, y0, tx + (float(k) - float(order.size() - 1) * 0.5) * FORM_GAP * -side, maxf(FLANK_GAP, float(m.r) * 4.5) * k / maxf(float(m.speed) * FLANK_PACE, 1.0))
			k += 1
		return
	if members.size() < 3:
		return
	if mv != "hover" and _fam_brain(fam, "leader") and _brain_roll("leader", LEADER_FROM, LEADER_SHARE):   # (not shooters: held in shape they would not fire)
		var lead: Dictionary = members[0]
		for m in members:   # the back of the shape, the middle first
			if float(m.pos.y) < float(lead.pos.y) - 1.0 or (absf(float(m.pos.y) - float(lead.pos.y)) <= 1.0 and absf(float(m.pos.x) - mid) < absf(float(lead.pos.x) - mid)):
				lead = m
		lead["leader"] = true
		for m in members:
			m["pack"] = int(lead.id)
			m["pack_left"] = LEADER_HOLD
		_ways_count("b_leader")
		return
	if _fam_brain(fam, "bearer") and _brain_roll("bearer", BEARER_FROM, BEARER_SHARE):
		var front: Dictionary = members[0]
		for m in members:   # the front of the shape, the middle first
			if float(m.pos.y) > float(front.pos.y) + 1.0 or (absf(float(m.pos.y) - float(front.pos.y)) <= 1.0 and absf(float(m.pos.x) - mid) < absf(float(front.pos.x) - mid)):
				front = m
		front["plate"] = BEARER_PLATE * float(front.hp_max)
		front["plate_max"] = float(front.plate)
		front.erase("sidestep")   # a bearer holds its line
		_ways_count("b_bearer")

func _flank_start(e: Dictionary, side: float, y0: float, tx: float, wait: float) -> void:
	var p0 := Vector2(-28.0 if side < 0.0 else FIELD_W + 28.0, y0)
	var p1 := Vector2(FIELD_W * (0.5 + 0.08 * side), y0 - 18.0)   # in level first, then the turn down
	var p2 := Vector2(clampf(tx, 40.0, FIELD_W - 40.0), FIELD_H * FLANK_LOW)
	e["flank"] = {"p0": p0, "p1": p1, "p2": p2, "u": 0.0, "wait": wait, "len": (p0.distance_to(p1) + p1.distance_to(p2) + p0.distance_to(p2)) * 0.5}
	e["form_t"] = 0.0
	e.pos = p0

# a flanker's move along its curve; once at the end it flies its own way
func _flank_step(e: Dictionary, delta: float) -> void:
	var f: Dictionary = e.flank
	if float(f.wait) > 0.0:
		f.wait = float(f.wait) - delta
		e.pos = Vector2(f.p0)
		return
	f.u = minf(float(f.u) + delta * float(e.speed) * FLANK_PACE / maxf(float(f.len), 1.0), 1.0)
	var u: float = f.u
	e.pos = Vector2(f.p0).lerp(Vector2(f.p1), u).lerp(Vector2(f.p1).lerp(Vector2(f.p2), u), u)
	if u >= 1.0:
		e.erase("flank")

# once a frame, before the bugs move: his motion, the packs, the plates
var _dbg_drift := 0.0   # (captures only: he slides by himself at this pace)
func _brains_tick(delta: float) -> void:
	if _dbg_drift != 0.0:
		soldier_pos.x = wrapf(soldier_pos.x + _dbg_drift * delta, 60.0, 420.0)
	if _hero_prev != Vector2.INF and delta > 0.0:
		_hero_v = _hero_v.lerp((soldier_pos - _hero_prev) / delta, minf(1.0, delta * 8.0))
	_hero_prev = soldier_pos
	_plates = 0
	_plated.clear()
	if not BRAINS:
		return
	var leaders := {}
	for e in enemies:
		if e.has("leader") and float(e.hp) > 0.0:
			leaders[int(e.id)] = true
		if float(e.get("plate", 0.0)) > 0.0 and float(e.hp) > 0.0:
			_plates += 1
			_plated.append(e)
	for e in enemies:
		if not e.has("pack") or float(e.hp) <= 0.0:
			continue
		if leaders.has(int(e.pack)):
			if float(e.pack_left) > 0.0 and float(e.pos.y) < FIELD_H * LEADER_LOW:
				e.pack_left = float(e.pack_left) - delta
				e.form_t = maxf(float(e.get("form_t", 0.0)), 0.1)
			continue
		# the leader is gone: the pack breaks and is dazed for a moment
		e.erase("pack")
		e.form_t = 0.0
		e["daze_t"] = SCATTER_T
		e["ss_v"] = (-1.0 if rng.randf() < 0.5 else 1.0) * rng.randf_range(110.0, 170.0)
		_ways_count("b_scatter")
		for k in 4:
			sparks.append({"pos": Vector2(e.pos), "vel": Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(40.0, 90.0), "life": 0.3, "col": Color(1.0, 0.85, 0.45)})

# one bug's turn, after its own move: the lean and the dash, the daze
func _brains_move(e: Dictionary, prev: Vector2, delta: float) -> void:
	if float(e.get("ss_lean", 0.0)) > 0.0:
		e.ss_lean = float(e.ss_lean) - delta
		e.pos = prev.lerp(e.pos, 0.3)   # it checks as it leans
		if float(e.ss_lean) <= 0.0:
			e["ss_v"] = float(e.ss_side) * SS_DASH
			sparks.append({"pos": Vector2(e.pos), "vel": Vector2(-float(e.ss_side) * 70.0, -10.0), "life": 0.25, "col": Color(0.8, 0.95, 1.0)})
	if float(e.get("daze_t", 0.0)) > 0.0:
		e.daze_t = float(e.daze_t) - delta
		e.pos = prev.lerp(e.pos, SCATTER_SLOW)
	var v: float = float(e.get("ss_v", 0.0))
	if absf(v) > 2.0:
		e.pos.x = clampf(e.pos.x + v * delta, 20.0, FIELD_W - 20.0)
		e.ss_v = v * exp(-6.0 * delta)
	elif v != 0.0:
		e.ss_v = 0.0

# a hero's bolt has hit a bug that sidesteps: it leans away from him and dashes out of his column
func _brains_hit(e: Dictionary, dmg: float) -> void:
	if not e.has("sidestep") or float(e.hp) - dmg <= 0.0 or float(e.get("ss_lean", 0.0)) > 0.0:
		return
	if int(e.get("ss_n", 0)) >= SS_MAX or float(e.get("ss_cd", -9.0)) > time_alive or float(e.get("form_t", 0.0)) > 0.0:
		return
	if e.has("flank") or e.has("pick_at") or e.has("runner") or float(e.get("freeze_t", 0.0)) > 0.0 or e.state == "hatch":
		return
	var side: float = 1.0 if e.pos.x >= soldier_pos.x else -1.0
	if e.pos.x < 80.0: side = 1.0
	elif e.pos.x > FIELD_W - 80.0: side = -1.0
	e["ss_n"] = int(e.get("ss_n", 0)) + 1
	e["ss_cd"] = time_alive + SS_CD
	_ways_count("b_sidestep")
	if STYLES and _fam(e) == 4:   # ENEMY STYLES: a Plasma bug does not lean and dash, it blinks out of his column
		_blink_hop(e, side)
		return
	e["ss_side"] = side
	e["ss_lean"] = SS_LEAN

# where a shooter aims at him: where he is, or (a smart one) where he is going
func _brain_aim(e: Dictionary, from: Vector2, shot_v: float) -> Vector2:
	if not e.has("aim_lead"):
		return soldier_pos
	var t: float = from.distance_to(soldier_pos) / maxf(shot_v, 1.0)
	var p: Vector2 = soldier_pos + _hero_v * t * AIM_LEAD
	return Vector2(clampf(p.x, 20.0, FIELD_W - 20.0), clampf(p.y, 110.0, BASE_Y - 40.0))

# half the width of a bearer's plate: BEARER_HALF, or wider under a big bug (it covers the body)
func _plate_half(e: Dictionary) -> float:
	return maxf(BEARER_HALF, float(e.r) * 1.6)

# a bolt going up into a bearer's plate stops there (true = it is spent)
func _plate_block(b: Dictionary, delta: float) -> bool:
	var v: Vector2 = b.vel
	if v.y >= 0.0 or b.get("ghost", false):
		return false
	var py0: float = float(b.pos.y) - v.y * delta
	for e in _plated:   # (only the bearers of this frame, gathered in _brains_tick)
		var pl: float = float(e.get("plate", 0.0))
		if pl <= 0.0 or float(e.hp) <= 0.0:
			continue
		var yp: float = float(e.pos.y) + float(e.r) + 8.0
		if py0 < yp or float(b.pos.y) > yp:
			continue
		if absf(float(b.pos.x) - float(e.pos.x)) > _plate_half(e):
			continue
		if not enemies.has(e):   # (gone since the list was made this frame)
			continue
		e.plate = pl - float(b.get("dmg", 1.0)) * _elem_mult
		e["plate_hit"] = 0.12
		_ways_count("b_blocked")
		var at := Vector2(float(b.pos.x), yp)
		_fx_add("impact", at, 16.0, 0.14, rng.randf() * TAU, 1.4, Color(0.7, 0.9, 1.0))
		if float(e.plate) <= 0.0:   # it breaks: shards fall away
			_ways_count("b_plate_broken")
			Sfx.play("shield")
			for k in 8:
				sparks.append({"pos": Vector2(e.pos) + Vector2(rng.randf_range(-_plate_half(e), _plate_half(e)), float(e.r) + 8.0), "vel": Vector2(rng.randf_range(-60.0, 60.0), rng.randf_range(20.0, 110.0)), "life": 0.45, "col": Color(0.7, 0.85, 1.0)})
		return true
	return false

# ------------------------------------------------------------------ SPOTTERS AND HOMING MISSILES (SETTLED-2026-12-05.md section 3)
# Settled by Luna and Claude, approved by Rudy 5 Dec with two changes: missiles do NOT blow up other bugs, and circle
# edges MAY overlap ("they come at random; the skill is dodging in time"). Read REVIEW-spotters-missiles.md.
# SPOTTERS: some of each family's shooters ("hover"), in place of an aimed shot at him, put a TARGET CIRCLE on the
#   ground where he IS at that moment (it never follows him). One grammar for every family: the target ring appears,
#   a closing ring shrinks onto it, and when the two meet the hit lands inside: a normal shot's size (GOO_DMG), never a
#   harder hit. Only the skin differs (SPOT_COLS): the Hive a green splat-ring (its mortar), the Scrap a red crosshair
#   (its artillery), the others a notched ring in their colour.
#   Ramp: the first comes alone, at the slowest shrink, in the last SPOT_LESSON_WAVES waves of a planet-1 stage from
#   SPOT_FROM (a lesson with no words); then up to SPOT_MAX at once by planet, shrinking in SPOT_T by planet. A spotter
#   is a share of a family's shooters (SPOT_SHARE by planet, rolled when it is made, like the brains' AIM_SHARE): each
#   family has ONE shooter (Spitter, Rivet Gun, Spitfire, Lancer, Arc Caster, Gunner), so every family gets it at once.
#   Fairness: edges may overlap, but the circles never cover more than SPOT_COVER of his flight area; none in the first
#   SPOT_CALM s of a wave (a spotter holds its aim through them); at most SPOT_BUDGET at once COUNTING a boss's marks (a boss waits a breath when it is full),
#   and a spotter holds fire while a boss mark is up. A spotter that may not place its circle fires its ordinary shot.
#   THE FLOOR (smoke-checked with these numbers): from the middle of a circle, SPOT_REACT s late, flying straight out
#   at the slowest hero's autopilot speed, he is SPOT_SPARE px or more past the edge when it lands, on every planet.
# HOMING MISSILES (the Scrap first, from MSL_FROM): a share of Rivet Guns carry a launcher (MSL_SHARE). Their shot at
#   him (not the dome's) is then one missile: a flash at the launcher, it turns slowly toward him (MSL_TURN), short fuel
#   (MSL_FUEL); with the fuel gone it tumbles (MSL_TUMBLE) and pops harmlessly. It never hurts a bug. It can be shot
#   down and pays like a small kill (one coin and 25 points with the 10 a shot-down shot gives). Its hit is a normal
#   shot's (GOO_DMG). At most MSL_MAX in the air; past that the gun fires its burst. Drawn with Luna's own Dart pieces,
#   small (enemies/scrap/dart_body + dart_flame): a little Dart.
# AUTO: the circles are marks to step out of (_spot_threat, read by the autopilot and the test player of balance_sim);
#   a missile is in the list of shots a little bigger (MSL_AI_OFF), so he slides hard out of its way, and it cannot
#   turn as fast as he slides (that breaks the lock); a tumbling one is left out.
# No text anywhere: the rings, the flash and the motion are the whole warning. Simulator: SIM_SPOTS=0 / SIM_MISSILES=0.
static var SPOTS: bool = OS.get_environment("SIM_SPOTS") != "0"
static var MISSILES: bool = OS.get_environment("SIM_MISSILES") != "0"
const SPOT_FROM := 8                 # the first stage with circles (planet 1, its late waves only)
const SPOT_LESSON_WAVES := 3         # planet 1: only in the last this many waves of a stage
const SPOT_SHARE := [0.45, 0.3, 0.3, 0.35, 0.35, 0.4]   # of a family's shooters, by planet (0 = planet 1: a little more, so the late-wave lesson comes)
const SPOT_MAX := [1, 1, 2, 2, 3, 3]                    # circles at once, by planet
const SPOT_T := [1.2, 1.1, 1.0, 0.95, 0.9, 0.9]         # s from the circle's start to the hit, by planet
const SPOT_R := 36.0                 # the target ring (the hit lands inside it)
const SPOT_OPEN := 2.3               # the closing ring starts this many times wider
const SPOT_BUDGET := 3               # circles and boss marks at once, at most
const SPOT_CALM := 2.0               # s at a wave's start with no circle (a spotter holds its aim through them)
const SPOT_COVER := 0.05             # the most of his flight area the circles may cover at once
const SPOT_REACT := 0.4              # the floor: s before he starts to move
const SPOT_SPARE := 40.0             # the floor: px past the edge he must be when it lands
const SPOT_HOLD := 0.3               # s a spotter waits before trying again while a boss mark is up (under SPIT_WARN: it stays drawn as about to fire, no new telegraph sound)
const SPOT_COLS := [Color(0.55, 1.0, 0.4), Color(1.0, 0.3, 0.24), Color(1.0, 0.6, 0.2), Color(0.8, 0.52, 1.0), Color(1.0, 0.9, 0.35), Color(1.0, 0.32, 0.62)]
const MSL_FROM := 14                 # the Scrap planet's 4th stage (the Rivet Gun comes at 12, the Dart at 14)
const MSL_SHARE := 0.35              # of Rivet Guns
const MSL_MAX := 2
const MSL_V := 185.0                 # px a second (he slides at 336-525)
const MSL_TURN := 1.5                # radians a second it can turn
const MSL_FUEL := 2.4
const MSL_TUMBLE := 0.45
const MSL_LEN := 32.0                # on screen, long side (24 read too small in the captures)
const MSL_AI_OFF := 6.0
var _spots: Array = []               # {pos, t, T, fam, from, ph}
var _wave_born := -99.0              # time_alive when this wave started (SPOT_CALM)
var _msl_tex: Array = []             # [body, flame] of Luna's Dart, or empty
var _spot_boss_due := -99.0          # time_alive until which a boss waits for room for her mark: spotters hold meanwhile (review: a steady stream of circles could keep her aimed attack waiting)

func _spot_pi() -> int:
	return clampi(StageData.area_index(_cstage()), 0, SPOT_T.size() - 1)

# a bug has just been made (_spawn): a spotter, or a Rivet Gun with a launcher?
func _spot_spawn(e: Dictionary) -> void:
	var id := String(e.type)
	if _preview or not StageData.ENEMIES.has(id) or StageData.is_boss(id) or String(StageData.ENEMIES[id].move) != "hover":
		return
	var cs: int = _cstage()
	if MISSILES and id == "rivet" and cs >= MSL_FROM and rng.randf() < MSL_SHARE:
		e["msl"] = true
		_ways_count("launchers")
		return
	if SPOTS and cs >= SPOT_FROM and rng.randf() < float(SPOT_SHARE[_spot_pi()]):
		e["spotter"] = true
		_ways_count("spotters")

# boss marks up right now (aimed at him or at the dome)
func _boss_marks_live() -> int:
	var n := 0
	for e in enemies:
		if e.has("lock"):
			n += 1
	return n

func _flight_area() -> float:
	return (FIELD_W - 48.0) * maxf(BASE_Y - 40.0 - 110.0, 1.0)

# may a spotter put a circle down now?
func _spot_ok() -> bool:
	if not _sp.is_empty():
		return false   # SET-PIECES: no circle of a spotter over a set-piece (a meteor lane brings its own)
	if time_alive - _wave_born < SPOT_CALM:
		return false
	var pi := _spot_pi()
	if pi == 0 and wave_index < waves.size() - SPOT_LESSON_WAVES:
		return false   # planet 1: only its late waves (the lesson)
	if _spots.size() >= int(SPOT_MAX[pi]) or _spots.size() + _boss_marks_live() >= SPOT_BUDGET:
		return false
	return float(_spots.size() + 1) * PI * SPOT_R * SPOT_R <= SPOT_COVER * _flight_area()

# a wave's first moments: a spotter waits them out (it holds its aim) where circles may come at all
func _spot_calm() -> bool:
	if time_alive - _wave_born >= SPOT_CALM:
		return false
	return _spot_pi() > 0 or wave_index >= waves.size() - SPOT_LESSON_WAVES

# a shooter's shot at him: 1 = a circle or a missile went out in its place, 2 = it holds fire (a boss mark is up, or
# a wave's first moments), 0 = it fires its ordinary shot
func _spot_try(e: Dictionary, mouth: Vector2) -> int:
	if e.has("msl"):
		if _msl_live() < MSL_MAX:
			_msl_launch(mouth)
			return 1
		return 0
	if not e.has("spotter"):
		return 0
	if _boss_marks_live() > 0 or time_alive < _spot_boss_due or _spot_calm():
		return 2
	if not _spot_ok():
		return 0
	_spot_place(_fam(e), mouth)
	return 1

func _spot_place(fam: int, from: Vector2) -> void:
	var at := Vector2(clampf(soldier_pos.x, 24.0, FIELD_W - 24.0), soldier_pos.y)
	_spots.append({"pos": at, "t": 0.0, "T": float(SPOT_T[_spot_pi()]), "fam": clampi(fam, 0, SPOT_COLS.size() - 1), "from": from, "ph": rng.randf() * TAU})
	_ways_count("spots")
	Sfx.play("spit", 1.5)

# once a frame: the circles close; when one has closed its hit lands inside it
func _spots_step(delta: float) -> void:
	if _spots.is_empty():
		return
	var live: Array = []
	for s in _spots:
		s.t = float(s.t) + delta
		if float(s.t) < float(s.T):
			live.append(s)
			continue
		var at: Vector2 = s.pos
		_burst(at, SPOT_R * 0.6, SPOT_COLS[int(s.fam)], 8)
		if at.distance_to(soldier_pos) < SPOT_R:
			if inv_t <= 0.0:
				stat_hit_bullet += 1
			if _hurt_pilot(GOO_DMG):
				_ways_count("spot_hits")
	_spots = live

# a circle as a threat to him at p, k decision steps (0.05 s each) from now (as a lob's landing: only the step nearest
# its hit counts, and one past the 0.7 s he looks ahead counts at his last step). Inside it and a little margin: not
# safe. (Read by the autopilot and the test player of balance_sim alike.)
func _spot_threat(p: Vector2, k: int) -> float:
	var worst := 9999.0
	for s in _spots:
		var land_in: float = float(s.T) - float(s.t)
		if k != mini(roundi(land_in / 0.05), 14):
			continue
		worst = minf(worst, p.distance_to(s.pos) - SPOT_R - 6.0 + 24.0)
	return worst

# the circles, on the ground (drawn before the hero, as the lobs' shadows): the target ring in its family's skin,
# the closing ring, a thin line back to the spotter for a blink. "Remove animations": no turning ticks, no wobble
# (the closing ring is the warning itself, so it stays)
func _draw_spots() -> void:
	var mo := UIKit.mo()
	var still: bool = mo != null and mo.reduced
	for s in _spots:
		_draw_spot(s, still)

# one target circle (a spotter's, or a meteor lane's: SET-PIECES): s = {pos, t, T, fam, from, ph}
func _draw_spot(s: Dictionary, still: bool) -> void:
	var u: float = clampf(float(s.t) / maxf(float(s.T), 0.01), 0.0, 1.0)
	var at: Vector2 = s.pos
	var fam: int = int(s.fam)
	var col: Color = SPOT_COLS[fam]
	var a: float = smoothstep(0.0, 0.1, float(s.t))
	var hot: Color = col.lerp(Color.WHITE, smoothstep(0.75, 1.0, u) * 0.6)
	if float(s.t) < 0.22:   # where it came from: a thin line from the spotter, for a blink
		draw_line(Vector2(s.from), at, Color(col, 0.35 * (1.0 - float(s.t) / 0.22)), 1.0, true)
	Backdrop.dot(self, at, SPOT_R, Color(col.darkened(0.55), (0.1 + 0.22 * u) * a))
	var spin: float = 0.0 if still else float(s.t) * 0.8
	match fam:
		0:   # the Hive's mortar: a splat-ring, blobs of goo round the edge
			draw_arc(at, SPOT_R, 0.0, TAU, 40, Color(hot, 0.75 * a), 2.0, true)
			for i in 9:
				var ang: float = float(s.ph) + TAU * i / 9.0
				var wob: float = 0.0 if still else sin(float(s.t) * 9.0 + i) * 1.2
				Backdrop.dot(self, at + Vector2(cos(ang), sin(ang)) * (SPOT_R + 1.5 * sin(i * 2.3)), 3.2 + (i % 3) * 0.9 + wob, Color(hot, 0.7 * a))
		1:   # the Scrap's artillery: a crosshair
			draw_arc(at, SPOT_R, 0.0, TAU, 40, Color(hot, 0.8 * a), 1.8, true)
			for i in 4:
				var d := Vector2.RIGHT.rotated(i * PI * 0.5)
				draw_line(at + d * (SPOT_R - 9.0), at + d * (SPOT_R + 7.0), Color(hot, 0.9 * a), 2.0, true)
				draw_line(at + d * 4.0, at + d * 10.0, Color(hot, 0.7 * a), 1.4, true)
		_:   # the others: a ring with six notches, turning slowly
			draw_arc(at, SPOT_R, 0.0, TAU, 40, Color(hot, 0.75 * a), 1.8, true)
			for i in 6:
				var d2 := Vector2.RIGHT.rotated(spin + i * TAU / 6.0)
				draw_line(at + d2 * (SPOT_R - 6.0), at + d2 * (SPOT_R + 3.0), Color(hot, 0.85 * a), 2.0, true)
	draw_arc(at, lerpf(SPOT_R * SPOT_OPEN, SPOT_R, u), 0.0, TAU, 48, Color(hot, (0.3 + 0.6 * u) * a), 1.6 + 1.4 * u, true)   # the closing ring

# --- the homing missiles
func _msl_live() -> int:
	var n := 0
	for b in enemy_bullets:
		if String(b.get("kind", "")) == "msl":
			n += 1
	return n

func _msl_launch(mouth: Vector2) -> void:
	var dir: Vector2 = (soldier_pos - mouth).normalized()
	enemy_bullets.append({"pos": mouth + dir * 6.0, "vel": dir * MSL_V, "kind": "msl", "fuel": MSL_FUEL, "ph": rng.randf() * TAU, "nobase": true})
	_fx_add("impact", mouth, 30.0, 0.28, rng.randf() * TAU, 1.7, Color(1.0, 0.72, 0.35))   # the launch flash
	for k in 6:
		sparks.append({"pos": mouth, "vel": dir.rotated(rng.randf_range(-1.2, 1.2)) * rng.randf_range(40.0, 110.0), "life": 0.3, "col": Color(1.0, 0.7, 0.3)})
	Sfx.play("spit", 0.65)
	_ways_count("missiles")

# one frame of a missile, before it moves: it turns toward him while it has fuel, then tumbles and pops. false = gone
func _msl_step(b: Dictionary, delta: float) -> bool:
	if float(b.pos.x) < -400.0:
		return false   # taken by the Guard drone
	var fuel: float = float(b.fuel) - delta
	b.fuel = fuel
	if fuel > 0.0:
		var cur: float = Vector2(b.vel).angle()
		var turn: float = clampf(angle_difference(cur, (soldier_pos - Vector2(b.pos)).angle()), -MSL_TURN * delta, MSL_TURN * delta)
		b.vel = Vector2.RIGHT.rotated(cur + turn) * MSL_V
		return true
	b.vel = Vector2(b.vel) * exp(-3.5 * delta) + Vector2(0.0, 40.0 * delta)   # out of fuel: it tumbles, slowing
	if fuel <= -MSL_TUMBLE:
		_burst(b.pos, 9.0, Color(1.0, 0.62, 0.3), 6)   # and pops: harmless, to him and to every bug
		_ways_count("msl_popped")
		return false
	return true

# shot down: it pays like a small kill (the 10 points every shot-down shot gives, 15 more, and one coin)
func _msl_down(b: Dictionary) -> void:
	score += 15
	gems.append({"pos": Vector2(b.pos), "tier": 0, "coin": true, "life": 16.0, "value": _streak_mult() / (_crowd(CROWD) * _heat_n()),
		"vel": Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(-70.0, -30.0))})
	_burst(b.pos, 10.0, Color(1.0, 0.7, 0.3), 6)
	_ways_count("msl_down")

func _msl_draw(c: CanvasItem, b: Dictionary) -> void:
	if _msl_tex.is_empty() and ResourceLoader.exists("res://enemies/scrap/dart_body.png"):
		_msl_tex = [load("res://enemies/scrap/dart_body.png"), load("res://enemies/scrap/dart_flame.png") if ResourceLoader.exists("res://enemies/scrap/dart_flame.png") else null]
	var fueled: bool = float(b.fuel) > 0.0
	var ang: float = Vector2(b.vel).angle() + PI * 0.5   # (her Dart points UP, nose first)
	var mo := UIKit.mo()
	if not fueled and not (mo != null and mo.reduced):
		ang += -float(b.fuel) * 14.0   # tumbling
	Backdrop.dot(c, b.pos, 9.0, Color(1.0, 0.55, 0.25, 0.22 if fueled else 0.08))   # a warm glow so it reads against the dark sky
	c.draw_set_transform(b.pos, ang, Vector2.ONE)
	if _msl_tex.is_empty():
		c.draw_rect(Rect2(-3.0, -MSL_LEN * 0.5, 6.0, MSL_LEN), Color(0.85, 0.45, 0.25))
		Backdrop.dot(c, Vector2(0.0, -MSL_LEN * 0.5), 3.0, Color(1.0, 0.3, 0.25))
	else:
		var bt: Texture2D = _msl_tex[0]
		var bw: float = MSL_LEN * bt.get_width() / bt.get_height()
		if fueled and _msl_tex[1] != null:   # the flame under it, flickering
			var ft: Texture2D = _msl_tex[1]
			var fl: float = MSL_LEN * (0.7 + 0.12 * sin(time_alive * 30.0 + float(b.ph)))
			var fw: float = fl * ft.get_width() / ft.get_height()
			c.draw_texture_rect(ft, Rect2(-fw * 0.5, MSL_LEN * 0.32, fw, fl), false)
		c.draw_texture_rect(bt, Rect2(-bw * 0.5, -MSL_LEN * 0.5, bw, MSL_LEN), false, Color(1.0, 0.92, 0.88) if fueled else Color(0.75, 0.7, 0.68))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# captures: CAP_CALL="_dbg_spots|two" (two circles mid-shrink), "|lesson" (the planet-1 lesson circle), "|missile"
func _dbg_spots(which: String) -> void:
	wave_spawn_t = 99.0
	enemies.clear()
	enemy_bullets.clear()
	_spots.clear()
	soldier_pos = Vector2(240.0, BASE_Y - 220.0)
	match which:
		"lesson":
			_spot_place(0, Vector2(150.0, FIELD_H * 0.3))
			_spots[0].t = 0.45
		"two":
			_spot_place(1, Vector2(120.0, FIELD_H * 0.3))
			_spots[0].pos = Vector2(170.0, BASE_Y - 230.0)
			_spots[0].t = 0.55
			_spot_place(3, Vector2(360.0, FIELD_H * 0.3))
			_spots[1].pos = Vector2(300.0, BASE_Y - 200.0)
			_spots[1].t = 0.2
		"missile":
			for i in 2:
				var r := _make_enemy("rivet", Vector2(130.0 + 220.0 * i, FIELD_H * 0.3))
				r.erase("variant")
				r.hp_max = 9999.0
				r.hp = 9999.0
				r.t = 10.0
				r.fire_t = 0.5 + 0.5 * i   # (they fire for real: the launch flash, then the missile)
				r["msl"] = true
				enemies.append(r)

# ------------------------------------------------------------------ ENEMY STYLES (ENEMY-VARIETY-PLAN.md)
# Rudy 2026-12-04: "the bugs and salvage enemies have similar minds and are just copies of each other with different
# skins ... the enemy that rushes down has the same style and does the same thing." Every family now plays each role
# its own way. The ROLE stays where it was (StageData.ENEMIES "move": a diver is still "dive", a shooter "hover"; the
# autopilot, the tilt, the brains, stage_intel.gd and the simulators read it); HOW a bug plays its role is a style read
# inside that role's code: "rush" for a diver, "fire" for a shooter, "way" for the rest (StageData header).
# Their MINDS are per family too (plan section 3b): which formation shapes a family flies and how it holds them,
# which ENEMY BRAINS it may roll (today's shares and start stages kept), and whether its shooter dodges bolts.
# A style is read per BUG (its "fam", StageData.family_of), never per planet: an Expedition, a Horde, Boss Rush and
# every sky past stage 60 mix the families. No new text on the fight screen; warnings are motion, lines and glows.
# ONE dial: SIM_STYLES=0 gives the fight exactly as it was before (for the before/after of the simulator).
# Built: step 1 (the fields, the minds), step 2 (the Hive: the Stinger's darts, the Spitter's lob, the Hive
# Mother's clutch, pickers at home from stage 6, the Stinger escort) and step 3 (the Scrap, its own block after the
# Hive's: the Mite's drone legs, the Hulk's conveyor and REBUILD, the Rivet Gun's rail and bursts, the Dart's curve
# and its escort, the Salvage Queen's crane) and step 4 (the AUTO answers, beside _ai_threat: a lob is a mark where
# it lands, not a straight shot (_lob_threat); any family's diver keeps its diver's size (_ai_diver); a bolt being
# pulled counts REB_HUNT lower in the hunt (_hunt_y); bursts and curves are read as the straight lines they are each
# frame, as a person reads them. The test player of balance_sim reads the same helpers.)
static var STYLES: bool = OS.get_environment("SIM_STYLES") != "0"
static var STYLES_OFF: PackedStringArray = OS.get_environment("SIM_STYLES_OFF").split(",", false)   # (simulator: SIM_STYLES_OFF=missile,drone puts those styles back to today's, to weigh one alone; the names: darts, lob, missile, burst, drone, conveyor, rebuild, crane, and "minds" for the brains per family)
# formations per family (0 Hive .. 5 Sentinel). Hive: arcs and Vs held loosely (each bug bobs in its place).
# Scrap: rows and columns held rigid, then they leave one by one. Magma: a falling file. Crystal: mirror-even Vs and
# arcs. Plasma: any shape, held half as long. Sentinel: wedges and rows, held longest (ESCORT_HOLD).
const FAM_SHAPES := [["arc", "vee"], ["row", "column"], ["column"], ["vee", "arc"], ["row", "vee", "column", "stairs", "arc"], ["vee", "row"]]
const FAM_HOLD := [1.0, 1.0, 1.0, 1.0, 0.5, 1.0]   # x FORM_HOLD (the Sentinel's is ESCORT_HOLD itself: _form_hold)
const FORM_STAGGER := 0.3    # Scrap: s between two machines leaving a held line, one by one
const HIVE_BOB := 16.0       # Hive: px a second of the bob each bug makes in its place while the shape holds
# the brains each family may roll (the rest never: a Mite no longer flinches like a Scout)
const FAM_BRAINS := [["sidestep", "leader"], ["bearer", "aim"], ["flank"], ["flank"], ["sidestep"], ["leader", "aim", "bearer"]]
const FAM_DODGE := [true, false, false, false, true, false]   # its shooter dodges bolts (the Hive alive; Plasma blinks)
const BLINK_HOP := 46.0      # Plasma: px of the blink that is its sidestep and its shooter's dodge
# THE HIVE STINGER (rush "darts"): from today's lock height it splits the way to its dome spot into three equal darts
# at today's dive speed, with a hover-twitch stop before each (three stops, STING_STOP each: 1.2 s to shoot it where
# the old lock gave 0.6). Each dart re-aims at its spot (it wobbles off its line in a stop). Tells: the wings spread in
# a stop and snap shut (STING_SNAP) as the body stretches just before the dart; a faint green flick a third of the
# next dart's length points the way. No red line: the red line and ring are the Sentinel's alone.
const STING_DARTS := 3
const STING_STOP := 0.4
const STING_SNAP := 0.15
const STING_TWITCH := 60.0   # px a second of its twitch from side to side in a stop
const STING_DRIFT := 14.0    # px a second it wobbles off its line in a stop
const STING_FLICK := 0.34    # the green flick, as a share of the next dart's length
const STING_ESC_SPOT := 0.5  # an escort Stinger's two darts close in to a spot this share of ESCORT_ABOVE above him
const RUSH_WARN_MAX := 6     # at most this many drawn rush warnings at once (red lines, green flicks); past it a bug keeps its own tell
var _rush_warns := 0
# THE HIVE SPITTER (fire "lob"): its goo flies in a slow arc (it grows as it rises, shrinks as it falls) to where
# he was at the spit, with a plain ring, its shadow, on that spot from the spit on. It hurts only where it lands (a
# splash about his size), never in flight, and can still be shot down in the air. Every third spit still lobs onto
# the dome, as before. Same damage as the old glob.
const LOB_SPEED := 135.0     # px a second along the ground (the old glob's speed): the arc lands when that glob would have
const LOB_T := [0.9, 2.6]    # but never quicker or slower than this
const LOB_R := 24.0          # the splash, about his size
const LOB_GROW := 0.9        # how much bigger the glob is drawn at the top of its arc
# THE HIVE MOTHER'S CLUTCH: in place of Scouts popping straight out of her back she drops a clutch, one of her own egg
# sacs (hive_sacs_full) a third of its size, that drifts down and hatches after CLUTCH_T into the same brood as before
# (3, or 4 below half her health). Shoot it (about two bolts) and none of them come. At most CLUTCH_MAX alive; past
# that she hatches them straight out, as before.
const CLUTCH_T := 2.5
const CLUTCH_MAX := 2
const CLUTCH_HP := 2.0       # x _hp_mult(), like a hatchling
const CLUTCH_SINK := 42.0    # px a second it sinks at
# pickers at home: the Hive's habit starts on its own planet (PICK_FROM_HOME), at a small share there; on a later
# planet's sky (the Scrap's first stages, where Hive Scouts still ease out) it is gone (_sky_family, in _spawn)
const PICK_FROM_HOME := 6
const PICK_SHARE_HOME := 0.15

# the family whose planet this sky is (0 Hive .. 5 Sentinel), or -1 for a sky that mixes families: an Expedition (its
# own roll), a rank or element trial, Boss Rush, or past MIX_ALL_FROM. Campaign, Horde and Today's Mission are built
# on StageData.waves(stage), a planet's own sky (its family eased in, the one before easing out).
func _sky_family() -> int:
	if run_mode or boss_rush or promo >= 0 or not etrial.is_empty() or stage > StageData.MIX_ALL_FROM:
		return -1
	return int(StageData.family_mix(stage)[0])

# a bug's family (0 Hive .. 5 Sentinel), kept on it when it is made (a hatchling has none: the Hive)
func _fam(e: Dictionary) -> int:
	return int(e.get("fam", 0))

# may this family roll that brain? (always, with the styles off)
func _fam_brain(fam: int, kind: String) -> bool:
	return not STYLES or STYLES_OFF.has("minds") or (FAM_BRAINS[clampi(fam, 0, FAM_BRAINS.size() - 1)] as Array).has(kind)   # ("minds" in SIM_STYLES_OFF: every family rolls every brain again, as before, to weigh the move alone)

# the formation shapes a kind of bug flies in
func _fam_shapes(id: String) -> Array:
	if not STYLES:
		return FORM_SHAPES
	return FAM_SHAPES[StageData.family_of(id)]

# how long a formation of this kind holds its shape
func _form_hold(id: String) -> float:
	if not STYLES:
		return FORM_HOLD
	var fam := StageData.family_of(id)
	return ESCORT_HOLD if fam == 5 else FORM_HOLD * float(FAM_HOLD[fam])

# a diver's way of rushing ("lock" = today's stop, red line, dive). A hunting boss escort flies its family's diver style.
func _rush_of(e: Dictionary) -> String:
	if not STYLES:
		return "lock"
	if e.has("rs"):
		return String(e.rs)
	var id: String = StageData.family_unit(_fam(e), "diver") if e.has("esc") else String(e.type)
	var r := _rush_style(id)
	e["rs"] = r   # (asked every frame: kept on the bug)
	return r

# the rush of a kind of bug (STYLES_OFF puts one style back to today's "lock")
func _rush_style(id: String) -> String:
	if not STYLES or not StageData.ENEMIES.has(id):
		return "lock"
	var r := String(StageData.ENEMIES[id].get("rush", "lock"))
	return "lock" if STYLES_OFF.has(r) else r

# a shooter's way of firing ("aimed" = today's straight shot)
func _fire_style(def: Dictionary) -> String:
	if not STYLES:
		return "aimed"
	var f := String(def.get("fire", "aimed"))
	return "aimed" if STYLES_OFF.has(f) else f

# is this one style on? ("rebuild", "crane": the Scrap's habit and its Queen; off with SIM_STYLES=0 or SIM_STYLES_OFF)
func _style_on(s: String) -> bool:
	return STYLES and not STYLES_OFF.has(s)

# one more rush warning drawn this frame? (RUSH_WARN_MAX; no cap with the styles off)
func _rush_warn_ok() -> bool:
	if not STYLES:
		return true
	_rush_warns += 1
	return _rush_warns <= RUSH_WARN_MAX

# a Plasma bug's blink: a short hop sideways with a streak of lightning (its sidestep, its shooter's dodge)
func _blink_hop(e: Dictionary, side: float) -> void:
	var from: Vector2 = e.pos
	e.pos.x = clampf(float(e.pos.x) + side * BLINK_HOP, 20.0, FIELD_W - 20.0)
	if from.y > 0.0 and _blinks.size() < 40:
		_blinks.append({"a": from, "b": Vector2(e.pos), "life": BLINK_T, "seed": rng.randf() * 100.0})

# --- the Stinger: a diver (or a hunting escort) that has reached its lock height starts its stops
func _sting_start(e: Dictionary) -> void:
	e.state = "stop"
	e.t_state = 0.0
	e["sting"] = STING_DARTS   # darts still to start
	e["stop_len"] = STING_STOP
	e["snap"] = STING_SNAP
	e["tw"] = -1.0 if rng.randf() < 0.5 else 1.0
	_ways_count("stinger_stops")

# one frame of a stop: it twitches side to side and wobbles off its line; true when the stop is over
func _sting_twitch(e: Dictionary, delta: float) -> bool:
	e.t_state = float(e.t_state) + delta
	var tw: float = float(e.tw)
	e.pos.x += (tw * STING_DRIFT + (STING_TWITCH if sin(float(e.t) * 23.0 + float(e.ph)) > 0.0 else -STING_TWITCH)) * delta
	e.pos.y += 4.0 * delta
	return float(e.t_state) >= float(e.stop_len)

# the stop is over: the next dart starts toward e.target, re-aimed from where it is now. esc: an escort's first two
# darts close in on a spot above him (two equal darts), its third goes on until it hits or misses
func _sting_go(e: Dictionary, speed: float, esc: bool) -> void:
	e.sting = int(e.sting) - 1
	var to: Vector2 = Vector2(e.target) - Vector2(e.pos)
	var dir: Vector2 = to.normalized() if to.length() > 0.5 else Vector2.DOWN
	e.dive_v = dir * speed
	if int(e.sting) > 0:
		e["leg_to"] = Vector2(e.pos) + dir * (to.length() / float(int(e.sting) + (0 if esc else 1)))
	else:
		e.erase("leg_to")   # the last dart: on to the end
	e.state = "dive"

# a dart under way: has it reached the end of its leg? (then the next stop; measured to a point, so a slowed or
# frozen Stinger still stops in the right place)
func _sting_leg_done(e: Dictionary) -> bool:
	if not e.has("leg_to"):
		return false
	if (Vector2(e.leg_to) - Vector2(e.pos)).dot(Vector2(e.dive_v)) > 0.0:
		return false
	e.erase("leg_to")
	e.state = "stop"
	e.t_state = 0.0
	e.tw = -float(e.tw) if rng.randf() < 0.6 else float(e.tw)
	return true

# the length of the dart that follows this stop (for the green flick)
func _sting_next_len(e: Dictionary) -> float:
	var d: float = (Vector2(e.target) - Vector2(e.pos)).length()
	var left: int = int(e.get("sting", 1))
	if e.has("esc"):
		return d / float(maxi(left - 1, 1))
	return d / float(maxi(left, 1))

# its tells, drawn under the body: the faint green flick that points the way in a stop
func _sting_draw(e: Dictionary, size: float) -> void:
	if not e.has("target"):
		return
	var sl: float = float(e.get("stop_len", STING_STOP))
	var ts: float = float(e.get("t_state", 0.0))
	var fk: float = smoothstep(0.0, minf(0.16, sl * 0.4), ts) * (1.0 - smoothstep(sl - 0.06, sl, ts))
	if fk <= 0.01:
		return
	var to: Vector2 = Vector2(e.target) - Vector2(e.pos)
	if to.length() < 1.0 or not _rush_warn_ok():   # (a warning slot is taken only by a flick that is drawn)
		return
	var dir: Vector2 = to.normalized()
	var a: Vector2 = Vector2(e.pos) + dir * size * 0.3
	draw_line(a, a + dir * _sting_next_len(e) * STING_FLICK, Color(0.55, 1.0, 0.45, 0.3 * fk), 2.0, true)

# --- the Spitter's lob: a goo glob in an arc from `from` to `to` (onto the dome when `base`)
func _lob(from: Vector2, to: Vector2, base: bool) -> void:
	var t: float = clampf(from.distance_to(to) / LOB_SPEED, float(LOB_T[0]), float(LOB_T[1]))
	enemy_bullets.append({"pos": from, "vel": (to - from) / t, "kind": "lob", "ph": rng.randf() * TAU, "to": to, "lt": 0.0, "lT": t, "base": base})
	_ways_count("lobs")

# where a lob aimed at the base lands: just inside the dome under that x
func _lob_dome_spot(x: float) -> Vector2:
	var cx: float = clampf(x, 40.0, FIELD_W - 40.0)
	var dx: float = (cx - FIELD_W * 0.5) / DOME_RX
	return Vector2(cx, BASE_Y - DOME_RY * sqrt(maxf(1.0 - dx * dx, 0.0)) * 0.9)

# one frame of a lob in the air (after it moved and was not shot down): false once it has landed (or is gone)
func _lob_step(b: Dictionary, delta: float) -> bool:
	if float(b.pos.x) < -400.0:
		return false   # taken by the Guard drone
	b.lt = float(b.lt) + delta
	if float(b.lt) < float(b.lT):
		return true
	var at: Vector2 = b.to
	_burst(at, LOB_R * 0.7, Color(0.75, 0.4, 1.0), 8)
	if at.distance_to(soldier_pos) < LOB_R:   # the splash: it hurts only here
		if inv_t <= 0.0:
			stat_hit_bullet += 1
		_hurt_pilot(float(b.get("dmg", GOO_DMG)))
	elif bool(b.get("base", false)) and Backdrop.inside_field(Vector2(FIELD_W / 2, BASE_Y), DOME_RX, DOME_RY, at):
		if shield > 0.0 and _pulse_live <= 0.0:
			_mx.ripple(at, MotionFx.shield_col(elite, _theme_col))
		_hurt_base(8.0)   # (as much as the old glob did on the dome)
	return false

# the lobs' shadow rings, on the ground: drawn on the field before the hero, so a shadow under him lies UNDER him
# (on the shot layer it lay over him as a dark disc: seen in the step-5 captures)
func _lob_shadows() -> void:
	for eb in enemy_bullets:
		if eb.get("kind", "") != "lob":
			continue
		var u: float = clampf(float(eb.lt) / maxf(float(eb.lT), 0.01), 0.0, 1.0)
		var at: Vector2 = eb.to
		var sr: float = LOB_R * (0.55 + 0.45 * u)
		Backdrop.dot(self, at, sr, Color(0.0, 0.0, 0.0, 0.16 + 0.2 * u))
		draw_arc(at, sr, 0.0, TAU, 24, Color(0.78, 0.45, 1.0, 0.25 + 0.45 * u), 1.5, true)

# a lob drawn (its shadow ring is _lob_shadows): the glob growing as it rises and shrinking as it falls
func _lob_draw(c: CanvasItem, eb: Dictionary) -> void:
	var u: float = clampf(float(eb.lt) / maxf(float(eb.lT), 0.01), 0.0, 1.0)
	var grow: float = 1.0 + LOB_GROW * sin(PI * u)
	var gt: Texture2D = _tex["goo"]
	var gh: float = 22.0 * grow
	var gw: float = gh * gt.get_width() / gt.get_height()
	var wob: float = sin(time_alive * 14.0 + float(eb.ph))
	c.draw_set_transform(eb.pos, Vector2(eb.vel).angle() + PI / 2.0, Vector2(1.0 - 0.08 * wob, 1.0 + 0.08 * wob))
	c.draw_texture_rect(gt, Rect2(-gw * 0.5, -gh * 0.5, gw, gh), false)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# --- the Hive Mother's clutch
func _clutches_alive() -> int:
	var n := 0
	for o in enemies:
		if String(o.type) == "clutch" and float(o.hp) > 0.0:
			n += 1
	return n

# she drops one clutch from her back holding `brood` hatchlings; false = too many alive, hatch them straight out
func _clutch_drop(boss: Dictionary, brood: int, live: Array) -> bool:
	if not STYLES or _clutches_alive() >= CLUTCH_MAX:
		return false
	var c := _make_enemy("clutch", Vector2(boss.pos) + Vector2(rng.randf_range(-14.0, 14.0), -40.0), true)
	c.hp = CLUTCH_HP * _hp_mult()
	c.hp_max = c.hp
	c.vel = Vector2(rng.randf_range(-45.0, 45.0), -40.0)
	c["brood"] = brood
	var her: float = float(StageData.ENEMIES[boss.type].size) * 1.35 * (0.68 if boss.get("mini", false) else 0.9)
	c["csz"] = her / 300.0 * 0.66 / 2.0   # her sacs' own scale (EnemyRig.draw_hive_mother), half of it (a third read as a pale bubble)
	live.append(c)
	_ways_count("clutches")
	return true

# a Scout hatchling, crumpled, thrown out of a sac (k: its place in the brood)
func _hatchling(at: Vector2, k: int) -> Dictionary:
	var s := {"id": next_enemy_id, "type": "scout", "pos": at + Vector2(float(k - 1) * 36.0, -54.0),
		"hp": 2.0 * _hp_mult(), "hp_max": 2.0 * _hp_mult(),
		"speed": 62.0 * StageData.speed_mult(stage), "r": 13.6, "ph": rng.randf() * TAU,
		"state": "hatch", "t": 0.0, "vel": Vector2(float(k - 1) * 45.0, -70.0), "fire_t": 9.0, "lay_t": 0.0, "laying": 0.0,
		"hatchling": true, "fold": 1.0}
	next_enemy_id += 1
	return s

# a clutch's move (the "clutch" arm of _update_enemies): it sinks, sways, and hatches
func _clutch_step(e: Dictionary, delta: float) -> void:
	e.vel.y = move_toward(float(e.vel.y), CLUTCH_SINK, 90.0 * delta)
	e.vel.x = float(e.vel.x) * exp(-2.0 * delta)
	e.pos += e.vel * delta + Vector2(sin(float(e.t) * 1.8 + float(e.ph)) * 10.0 * delta, 0.0)
	if float(e.hp) <= 0.0 or e.has("hatched_out"):
		return
	if float(e.t) >= CLUTCH_T or float(e.pos.y) > BASE_Y - DOME_RY - 70.0:
		e["hatched_out"] = true   # (_update_enemies drops it quietly: nothing to collect)
		for k in int(e.get("brood", 3)):
			var s := _hatchling(Vector2(e.pos) + Vector2(0.0, 44.0), k)
			s.pos = Vector2(e.pos) + Vector2(float(k - 1) * 18.0, 0.0)
			spawned.append(s)
		_burst(e.pos, 22.0, Color(0.71, 0.55, 1.0), 12)

func _clutch_draw(e: Dictionary) -> void:
	var u: float = clampf(float(e.t) / CLUTCH_T, 0.0, 1.0)
	var flinch: float = float(e.get("hit_t", 0.0))
	var bright: float = 1.0 + 1.8 * sin(clampf(flinch / HIT_FLINCH_T, 0.0, 1.0) * PI) if flinch > 0.0 else 1.0
	var sc: float = float(e.get("csz", 0.16)) * (1.0 + 0.05 * sin(float(e.t) * 5.0 + float(e.ph)) + 0.14 * smoothstep(0.6, 1.0, u))   # it breathes, and swells before it hatches
	var rot: float = sin(float(e.t) * 1.8 + float(e.ph)) * 0.15
	var empty_a: float = smoothstep(CLUTCH_T - 0.3, CLUTCH_T, float(e.t))
	Backdrop.dot(self, e.pos, 22.0, Color(0.7, 0.45, 1.0, 0.12 + 0.1 * u))
	EnemyRig.tint = _status_tint(e)
	if empty_a < 1.0:
		EnemyRig._draw_tex(self, EnemyRig._t("hive_sacs_full"), e.pos, sc, rot, Vector2(0.5, 0.5), false, 1.0 - empty_a, Transform2D.IDENTITY, bright)
	if empty_a > 0.0:
		EnemyRig._draw_tex(self, EnemyRig._t("hive_sacs_empty"), e.pos, sc, rot, Vector2(0.5, 0.5), false, empty_a, Transform2D.IDENTITY, bright)
	EnemyRig.tint = Color.WHITE
	_draw_status(e, float(StageData.ENEMIES.clutch.size) * 1.35)

# ---- ENEMY STYLES, THE SCRAP (step 3 of ENEMY-VARIETY-PLAN.md): machines move in straight lines at steady speeds,
# stop hard, and Rebuild each other. Every piece is Luna's (the rotors, the Hulk's two panels, the Rivet Gun's pod,
# the Dart's flame, the Queen's arms); the warnings are the glows, rings and weld lines the fight already draws.
# THE MITE (way "drone"): straight down or straight sideways only, never a diagonal or a wobble; a hard stop
# (DRONE_STOP) between two legs and a turn of 90 degrees. One steady speed on every leg, set so its pace down the
# screen stays its own speed. The whole Mite leans toward where it is going; its rotors keep their blur.
const DRONE_DOWN := 0.9      # s of a leg straight down
const DRONE_SIDE := 0.35     # s of a leg sideways
const DRONE_STOP := 0.3      # s of each hard stop
const DRONE_TILT := 0.3      # how far it leans into a sideways leg
# THE RIVET GUN (fire "burst"): it slides along a straight rail sideways, stops, its pod fills, then fires BURST_N
# rivets on one line BURST_GAP apart. Each rivet does today's rivet damage, but a burst lands AT MOST ONCE: its
# rivets share a number, and once one has reached him the others do nothing (_burst_spend), whether that one hurt
# him or was evaded, swallowed by his moment of safety or taken by the Guard drone, and once he has shot one down,
# the Warden drone has swatted one, the Core Pulse has swept one away or a wall has stopped one, the rest are spent
# too (_burst_gone): a burst is never more likely to land than one rivet was. Every third burst goes for
# the dome, the three together doing what one rivet did there. A machine: it never dodges (FAM_DODGE).
const BURST_N := 3
const BURST_GAP := 0.12
const RAIL_V := 70.0               # px a second along its rail
const RAIL_STEP := [70.0, 150.0]   # how far one slide goes
var _burst_id := 0           # the number of the last burst
var _burst_done := PackedInt32Array([-1, -1, -1, -1, -1, -1, -1, -1])   # the last bursts that are spent (a ring: two Rivet Guns may fire at once)
var _burst_at := 0           # the next slot of that ring

# a burst is spent: its other rivets do nothing to him
func _burst_spend(bid: int) -> void:
	if _burst_done.has(bid):
		return
	_burst_done[_burst_at] = bid
	_burst_at = (_burst_at + 1) % _burst_done.size()

func _burst_spent(bid: int) -> bool:
	return _burst_done.has(bid)

# a shot the player's side took out of the air (shot down, swatted, swept by the Core Pulse, stopped by a wall): if it
# was a rivet of a burst, the whole burst is spent, as that one rivet would have been the end of it before
func _burst_gone(b: Dictionary) -> void:
	if b.has("bid"):
		_burst_spend(int(b.bid))
# THE DART (rush "missile"): it comes in alone at a top corner (the sides take turns, never in a formation), its
# flame flares (MIS_FLARE), then it flies a curve worked out ONCE at launch (MIS_N points) onto the dome over one
# pod, whose rim glows amber until it lands or dies. It never steers, never stops, never orbits; its speed is set so
# the whole way takes no less time than the old fly, lock and dive did.
const MIS_N := 14
const MIS_FLARE := 0.35
const MIS_CORNER := Vector2(28.0, 92.0)   # where a Dart comes in (x from the side it comes from)
var _mis_side := 1.0         # the corner of the next Dart
# REBUILD (the Scrap habit, in place of "mend and plate up"): a Junk Bolt near a living Hulk (SALV_R) or the Salvage
# Queen (QUEEN_REACH) is pulled in along the weld line (the bolt does the looking, as before). One bolt = one Mite:
# the Hulk stops, its two side panels swing out, weld sparks fly from its middle, and REB_T later a Mite grows out
# of its front (40% to full size, its rotors spinning up) and flies off. The Queen takes it into her hold and a Mite
# comes out of it. Shoot the bolt (one hit) or the machine to stop it. At most REB_AT_ONCE machines rebuild at once,
# REB_WAVE Mites a wave, and a rebuilt Mite never leaves a bolt (no endless loop); it gives gems like any Mite.
const REB_T := 1.5
const REB_GROW := 0.6
const REB_AT_ONCE := 2
const REB_WAVE := 6
var _rb_n := 0               # machines rebuilding right now (counted once a frame in _ways_tick)
var _rb_wave := 0            # Mites rebuilt (or under way) this wave
# THE SALVAGE QUEEN, a crane on a rail: side to side at one speed (CRANE_V), a stop at each end (CRANE_STOP), no
# sway. Her hold opens only at a stop (same Mites, same timing as before). Angry, her Darts come as a PAIR at every
# other stop (about the Darts a minute of her old one every 7 s), on their curves. Her round is QUEEN_ROUND ("burst"
# = three rivets on one line, the same one-hit rule); her rivet sweep stays her special.
const CRANE_X := [0.22, 0.78]   # the ends of her rail, as shares of the field
const CRANE_V := 60.0
const CRANE_STOP := 2.5
const QUEEN_REACH := 250.0
const QUEEN_BURST_V := 220.0
const QUEEN_ROUND := ["burst", "aim", "burst", "special", "base", "burst"]

# a fodder's or a tank's way of moving ("" = today's)
func _way_of(def: Dictionary) -> String:
	var w := String(def.get("way", "")) if STYLES else ""
	return "" if STYLES_OFF.has(w) else w

# --- the Mite: one frame of its legs (the "flit" arm)
func _drone_step(e: Dictionary, delta: float) -> void:
	if not e.has("dr_t"):   # its first leg: down, or sideways when it leaves a held line (one by one at right angles)
		var first_side: bool = e.has("form_t") or e.has("rebuilt")   # (a rebuilt Mite leaves its Hulk sideways: going down it hid under the Hulk, seen in the captures)
		e["dr_leg"] = 1 if first_side else 0
		e["dr_t"] = DRONE_SIDE if first_side else DRONE_DOWN * rng.randf_range(0.3, 1.0)
		e["dr_stop"] = 0.0
		e["dr_dx"] = _mite_side(e)
	if float(e.dr_stop) > 0.0:   # a hard stop: then a turn of 90 degrees
		e.dr_stop = float(e.dr_stop) - delta
		if float(e.dr_stop) <= 0.0:
			e.dr_leg = 1 - int(e.dr_leg)
			e.dr_t = DRONE_SIDE if int(e.dr_leg) == 1 else DRONE_DOWN
			if int(e.dr_leg) == 1:
				e.dr_dx = _mite_side(e)
		return
	var v: float = float(e.speed) * (DRONE_DOWN + DRONE_SIDE + 2.0 * DRONE_STOP) / DRONE_DOWN   # (its pace down the screen stays its speed)
	if int(e.dr_leg) == 0:
		e.pos.y += v * delta
	else:
		e.pos.x += float(e.dr_dx) * v * delta
	e.dr_t = float(e.dr_t) - delta
	if float(e.dr_t) <= 0.0 or (int(e.dr_leg) == 1 and (float(e.pos.x) < 30.0 or float(e.pos.x) > FIELD_W - 30.0)):
		e.dr_stop = DRONE_STOP

func _mite_side(e: Dictionary) -> float:
	if float(e.pos.x) < 110.0:
		return 1.0
	if float(e.pos.x) > FIELD_W - 110.0:
		return -1.0
	return -1.0 if rng.randf() < 0.5 else 1.0

# its lean: into a sideways leg, upright going down and in a stop
func _mite_tilt(e: Dictionary) -> float:
	if int(e.dr_leg) == 1 and float(e.dr_stop) <= 0.0:
		return float(e.dr_dx) * DRONE_TILT
	return 0.0

# --- the Rivet Gun: its rail (the "hover" arm, once it hangs at its height)
func _rail_step(e: Dictionary, delta: float) -> void:
	e.pos.y += 8.0 * delta   # (the old drift's slow sink: it still comes down in time)
	if e.has("bu_left") or not e.has("rail_to"):
		return   # stopped: its pod fills, it fires
	e.pos.x = move_toward(float(e.pos.x), float(e.rail_to), RAIL_V * delta)
	if absf(float(e.pos.x) - float(e.rail_to)) < 0.5:
		e.erase("rail_to")

func _rail_next(e: Dictionary) -> void:
	var sd: float = 1.0 if float(e.pos.x) < 120.0 else (-1.0 if float(e.pos.x) > FIELD_W - 120.0 else (-1.0 if rng.randf() < 0.5 else 1.0))
	e["rail_to"] = clampf(float(e.pos.x) + sd * rng.randf_range(float(RAIL_STEP[0]), float(RAIL_STEP[1])), 40.0, FIELD_W - 40.0)

# a burst starts: the first rivet now, the rest BURST_GAP apart on the same line
func _burst_start(e: Dictionary, mouth: Vector2, dir: Vector2, v: float, at_base: bool) -> void:
	_burst_id += 1
	e["bu_left"] = BURST_N - 1
	e["bu_t"] = BURST_GAP
	e["bu_from"] = mouth
	e["bu_dir"] = dir
	e["bu_v"] = v
	e["bu_bid"] = _burst_id
	e["bu_base"] = at_base
	_rivet_shot(mouth, dir, v, _burst_id, at_base)
	_ways_count("bursts")

func _burst_step(e: Dictionary, delta: float) -> void:
	if float(e.get("freeze_t", 0.0)) > 0.0 or _hk_blind(e):
		return   # frozen or blinded: it holds the rest
	e.bu_t = float(e.bu_t) - delta
	if float(e.bu_t) > 0.0:
		return
	e.bu_t = BURST_GAP
	e.bu_left = int(e.bu_left) - 1
	_rivet_shot(Vector2(e.bu_from), Vector2(e.bu_dir), float(e.bu_v), int(e.bu_bid), bool(e.bu_base))
	if int(e.bu_left) <= 0:
		for k in ["bu_left", "bu_t", "bu_from", "bu_dir", "bu_v", "bu_bid", "bu_base"]:
			e.erase(k)
		_rail_next(e)

func _rivet_shot(from: Vector2, dir: Vector2, v: float, bid: int, at_base: bool) -> void:
	# (every rivet of a burst that reaches the dome, aimed there or a miss that flew on, does a third of what one did)
	var rb := {"pos": from + dir * 4.0, "vel": dir * v, "kind": "rivet", "ph": rng.randf() * TAU, "bid": bid, "bdmg": 8.0 / float(BURST_N)}
	if at_base:
		rb["at_base"] = true
	enemy_bullets.append(rb)

# --- the Dart: its curve, worked out once. `swing` = the way it bends (+1 to the right); t_min = the least time the
# whole way may take (the old fly, lock and dive); it flares MIS_FLARE before it goes (part of that time)
func _mis_launch(e: Dictionary, swing: float, t_min: float) -> void:
	var p0: Vector2 = e.pos
	var pod := -1
	var tx: float = FIELD_W * rng.randf_range(0.18, 0.82)
	if not _pods.is_empty():
		pod = rng.randi() % _pods.size()
		tx = float(Vector2(_pods[pod].pos).x)
	var p2: Vector2 = _lob_dome_spot(tx)
	var corner: bool = p0.x < 60.0 or p0.x > FIELD_W - 60.0
	var p1 := Vector2(clampf(p0.x + swing * FIELD_W * (0.65 if corner else 0.35), 40.0, FIELD_W - 40.0), p0.y + (FIELD_H * 0.16 if corner else -30.0))
	_mis_path(e, p0, p1, p2, 0.0, t_min)
	if pod >= 0:
		e["mpp"] = Vector2(_pods[pod].pos)   # the pod it is coming for (its rim glows)
	_ways_count("darts")

func _mis_path(e: Dictionary, p0: Vector2, p1: Vector2, p2: Vector2, beyond: float, t_min: float) -> void:
	var pts := PackedVector2Array()
	var last: Vector2 = p0
	var reach := 0.0   # the length to p2
	for i in MIS_N:
		var u: float = float(i + 1) / float(MIS_N)
		var q: Vector2 = p0.lerp(p1, u).lerp(p1.lerp(p2, u), u)
		reach += last.distance_to(q)
		pts.append(q)
		last = q
	if beyond > 0.0:   # (an escort's curve runs on a little past where he was)
		pts.append(p2 + (p2 - p1).normalized() * beyond)
	e["mis"] = pts
	e["mi"] = 0
	e["mdir"] = (pts[0] - p0).normalized()
	e["mhold"] = MIS_FLARE
	e["mv"] = reach / maxf(t_min - MIS_FLARE, 0.4)
	e.target = p2
	e.state = "dive"
	e.t_state = 0.0

# the time the old way took from y0: fly to the lock height, lock 0.6 s, dive to ty
func _mis_time(e: Dictionary, def: Dictionary, y0: float, ty: float) -> float:
	var v: float = maxf(float(e.speed), 1.0)
	var ly: float = FIELD_H * float(e.get("lock_y", 0.24))
	return maxf(ly - y0, 0.0) / (v * 1.3) + 0.6 + maxf(ty - maxf(ly, y0), 0.0) / (v * float(def.get("dive_mult", 2.0)))

# a wave's Dart sets off from its corner (the "dive" arm, its first frame)
func _mis_wave(e: Dictionary, def: Dictionary) -> void:
	var swing: float = 1.0 if float(e.pos.x) < FIELD_W * 0.5 else -1.0
	_mis_launch(e, swing, _mis_time(e, def, 60.0, BASE_Y - DOME_RY * 0.85))

# one frame along its curve; false once it has run off the end (it then flies straight on, along its last line)
func _mis_step(e: Dictionary, delta: float) -> bool:
	if float(e.mhold) > 0.0:
		e.mhold = float(e.mhold) - delta   # its flame flares; it has not set off
		return true
	var pts: PackedVector2Array = e.mis
	var i: int = int(e.mi)
	var step: float = float(e.mv) * delta
	while step > 0.0 and i < pts.size():
		var to: Vector2 = pts[i] - Vector2(e.pos)
		var d: float = to.length()
		if d <= step:
			e.pos = pts[i]
			step -= d
			i += 1
		else:
			e.mdir = to / d
			e.pos = Vector2(e.pos) + to / d * step
			step = 0.0
	e.mi = i
	if i >= pts.size():
		e.pos = Vector2(e.pos) + Vector2(e.mdir) * step
		return false
	return true

# its tells, under the body: the flame flaring at launch, the amber rim of the pod it is coming for
func _mis_draw(e: Dictionary, size: float, ang: float) -> void:
	var fl: float = clampf(float(e.get("mhold", 0.0)) / MIS_FLARE, 0.0, 1.0)
	if fl > 0.0:
		var at: Vector2 = EnemyRig.machine_anchor(String(e.type), "flame", e.pos, size, ang) if EnemyRig.is_machine(String(e.type)) else Vector2(e.pos)
		Backdrop.dot(self, at, size * (0.3 + 0.25 * sin(PI * (1.0 - fl))), Color(1.0, 0.7, 0.3, 0.45 * sin(PI * (1.0 - fl)) + 0.15))
	if e.has("mpp") and _rush_warn_ok():
		var pp: Vector2 = e.mpp
		var pul: float = 0.6 + 0.4 * sin(time_alive * 9.0 + float(e.ph))
		var pr: float = Backdrop.POD_D * 0.5 * FIELD_W / 480.0 + 3.0
		Backdrop.dot(self, pp, pr * 1.25, Color(1.0, 0.65, 0.2, 0.12 * pul))
		draw_arc(pp, pr, 0.0, TAU, 32, Color(1.0, 0.68, 0.25, 0.4 + 0.4 * pul), 2.5, true)

# --- Rebuild: a bolt has reached its machine
func _rebuild_start(m: Dictionary) -> void:
	m["rb_t"] = REB_T
	_rb_n += 1
	_rb_wave += 1
	_ways_count("rebuilds")
	_fx_add("spark", Vector2(m.pos), 34.0, 0.3, rng.randf() * TAU, 1.6, Color(1.0, 0.85, 0.35))

# a machine rebuilding (from _ways_move, after its own move): the Hulk stands still with its panels out while the
# sparks fly, then the Mite comes out of its front; the Queen goes on along her rail and the Mite leaves her hold
func _rebuild_step(e: Dictionary, prev: Vector2, delta: float) -> void:
	if float(e.hp) <= 0.0 or e.has("dying"):   # shot down mid-build (or the Queen in her death throes): no Mite comes out
		e.erase("rb_t")   # (a dying Queen stays in the sky for BOSS_DIE_T and her loot; her Mite would outlive her burst)
		return
	var t: float = float(e.rb_t)
	var hulk: bool = String(e.type) != "queen"
	if t > 0.0:
		if hulk:
			e.pos = prev   # it stops to build
		if float(e.get("freeze_t", 0.0)) > 0.0:
			return
		var mid: Vector2 = Vector2(e.pos) if hulk else EnemyRig.machine_anchor("queen", "hold", Vector2(e.pos), float(e.get("dsz", 146.0)))   # (the Hulk's middle; her hold)
		if rng.randf() < delta * 22.0:   # the weld sparks at its middle
			sparks.append({"pos": mid + Vector2(rng.randf_range(-6.0, 6.0), rng.randf_range(-4.0, 6.0)), "vel": Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(40.0, 120.0), "life": 0.3, "col": Color(1.0, 0.8, 0.3)})
		t -= delta
		if t <= 0.0:
			var m := _make_enemy("mite", mid + (Vector2(0.0, float(StageData.ENEMIES.hulk.size) * 1.35 * 0.42) if hulk else Vector2(rng.randf_range(-20.0, 20.0), -4.0)), true)   # (out of the Hulk's front, its lower edge)
			m["rebuilt"] = true   # it never leaves a bolt, and the boss entrance does not send it back to the wave
			m.state = "hatch"
			m.vel = Vector2(0.0, 30.0) if hulk else Vector2(rng.randf_range(-50.0, 50.0), -60.0)
			spawned.append(m)
			_burst(Vector2(m.pos), 10.0, Color(1.0, 0.8, 0.35), 6)
	else:
		t -= delta   # done: the panels swing back in
	e.rb_t = t
	if hulk:
		e["ext"] = move_toward(float(e.get("ext", 0.0)), 1.0 if t > 0.0 else 0.0, delta * 4.0)
		if t < 0.0 and float(e.ext) <= 0.0:
			e.erase("rb_t")
	elif t < 0.0:
		e.erase("rb_t")

# a Junk Bolt looks for a machine to rebuild it into a Mite (from _ways_move; bolts are few, the loop is theirs)
func _bolt_rebuild(e: Dictionary, delta: float) -> void:
	if _rb_n >= REB_AT_ONCE or _rb_wave >= REB_WAVE:
		return   # no room: it drifts down like a spore
	var best = null
	var bs := 1e9
	for o in enemies:
		var ot := String(o.type)
		if (ot != "hulk" and ot != "queen") or float(o.hp) <= 0.0 or float(o.pos.y) < 20.0 or float(o.get("rb_t", 0.0)) > 0.0:
			continue
		if ot == "queen" and (not o.get("arrived", false) or o.has("dying") or o.has("enter")):
			continue
		var d: float = Vector2(o.pos).distance_to(e.pos)
		if d < (QUEEN_REACH if ot == "queen" else SALV_R) and d < bs:
			bs = d
			best = o
	if best == null:
		return
	var queen: bool = String(best.type) == "queen"
	var dest: Vector2 = EnemyRig.machine_anchor("queen", "hold", Vector2(best.pos), float(best.get("dsz", 146.0))) if queen else Vector2(best.pos)   # (into her hold)
	var to: Vector2 = dest - Vector2(e.pos)
	if to.length() < (18.0 if queen else float(best.r) + 6.0):
		_rebuild_start(best)
		e.pos = Vector2(FIELD_W * 0.5, FIELD_H + 400.0)   # used up: it leaves the field without a kill
		return
	e.pos = Vector2(e.pos) + to.normalized() * SALV_PULL * delta
	e["pull_t"] = time_alive   # (a bolt being pulled: for the autopilot's hunt, ENEMY-VARIETY-PLAN.md section 5)
	if queen:
		best["arm_t"] = time_alive   # her arms swing in (her own key: pull_t is the bolt's, which the hunt reads)
	_way_lines.append([Vector2(e.pos), dest, "weld", 0.0])

# --- the Salvage Queen's crane (the boss move, once she has arrived)
func _crane_step(e: Dictionary, def: Dictionary, enraged: bool, delta: float, live: Array) -> void:
	var lo: float = FIELD_W * float(CRANE_X[0])
	var hi: float = FIELD_W * float(CRANE_X[1])
	if e.has("side"):   # one of a Boss Rush pair: her rail is her own half of the sky
		lo = FIELD_W * (0.5 + 0.24 * float(e.side) - 0.13)
		hi = FIELD_W * (0.5 + 0.24 * float(e.side) + 0.13)
	e["ext"] = move_toward(float(e.get("ext", 0.0)), 1.0 if time_alive - float(e.get("arm_t", -9.0)) < 0.2 else 0.0, delta * 3.0)   # her arms swing in while she pulls a bolt
	if not e.has("cr_to"):
		e["cr_to"] = hi if float(e.pos.x) < (lo + hi) * 0.5 else lo
		e["cr_stop"] = 0.0
		e["cr_n"] = 0
	if float(e.cr_stop) > 0.0 or float(e.get("laying", 0.0)) > 0.0:   # at a stop (and while her hold is open)
		e.cr_stop = float(e.cr_stop) - delta
		return
	e.pos.x = move_toward(float(e.pos.x), float(e.cr_to), CRANE_V * delta)
	if absf(float(e.pos.x) - float(e.cr_to)) < 0.5:
		e.cr_stop = CRANE_STOP
		e.cr_to = lo if absf(float(e.cr_to) - hi) < 1.0 else hi
		e.cr_n = int(e.cr_n) + 1
		if enraged and int(e.cr_n) % 2 == 0:   # angry: a pair of Darts at every other stop
			for k in 2:
				var sd: float = -1.0 if k == 0 else 1.0
				var d := _make_enemy(String(def.get("launches", "dart")), Vector2(e.pos) + Vector2(sd * 30.0, -10.0))
				d.lock_y = (float(e.pos.y) + 60.0) / FIELD_H
				if _rush_of(d) == "missile":
					_mis_launch(d, sd, _mis_time(d, StageData.ENEMIES[d.type], float(d.pos.y), BASE_Y - DOME_RY * 0.85))
				live.append(d)
			_burst(e.pos, 16.0, Color(1.0, 0.75, 0.3), 8)

# is she at a stop? (her hold opens only there)
func _crane_stopped(e: Dictionary) -> bool:
	return not (String(e.type) == "queen" and _style_on("crane")) or float(e.get("cr_stop", 0.0)) > 0.0

# a boss's round of attacks
func _boss_round(e: Dictionary) -> Array:
	if e.get("mini", false):
		return BOSS_ROUND_MINI
	if String(e.type) == "queen" and _style_on("crane"):
		return QUEEN_ROUND
	return BOSS_ROUND

# the tells, drawn over the bug: the leader's halo and crest, the daze, the plate, a smart shooter's reticle
func _draw_brains(e: Dictionary, size: float) -> void:
	if e.has("leader"):
		var gold := Color(1.0, 0.82, 0.35)
		var pul: float = 0.5 + 0.5 * sin(time_alive * 3.0 + float(e.ph))
		draw_arc(Vector2(e.pos), size * 0.62, 0.0, TAU, 28, Color(gold, 0.22 + 0.18 * pul), 2.0, true)
		var top: Vector2 = Vector2(e.pos) + Vector2(0.0, -size * 0.62 - 5.0)
		for k in 3:   # a small three-point crest above it
			Backdrop.dot(self, top + Vector2((k - 1) * 6.0, -3.0 if k == 1 else 0.0), 2.2, Color(gold, 0.85))
	if float(e.get("daze_t", 0.0)) > 0.0:
		var dk: float = clampf(float(e.daze_t) / 0.3, 0.0, 1.0)
		for k in 2:   # two little sparks circling over its head
			var a: float = time_alive * 9.0 + PI * k
			Backdrop.dot(self, Vector2(e.pos) + Vector2(cos(a) * size * 0.32, -size * 0.45 + sin(a) * size * 0.1), 3.2, Color(1.0, 0.9, 0.5, 0.9 * dk))
	var pl: float = float(e.get("plate", 0.0))
	if pl > 0.0:
		var k2: float = pl / maxf(float(e.get("plate_max", 1.0)), 1.0)
		var flash: float = float(e.get("plate_hit", 0.0))
		if flash > 0.0:
			e.plate_hit = flash - get_process_delta_time()
		var y: float = float(e.pos.y) + float(e.r) + 8.0
		var pts := PackedVector2Array()
		for i in 13:   # a shallow curved plate, bowed toward him
			var u: float = float(i) / 12.0 * 2.0 - 1.0
			pts.append(Vector2(float(e.pos.x) + u * _plate_half(e), y - 7.0 * u * u))
		var steel := Color(0.55, 0.72, 0.9).lerp(Color.WHITE, clampf(flash * 6.0, 0.0, 1.0))
		draw_polyline(pts, Color(0.1, 0.16, 0.26, 0.85), 7.0, true)
		draw_polyline(pts, Color(steel, 0.45 + 0.5 * k2), 4.0, true)
		draw_polyline(pts, Color(0.85, 0.95, 1.0, 0.35 + 0.5 * k2), 1.2, true)   # its lit edge
	if e.has("aim_lead") and float(e.fire_t) < AIM_WARN and e.pos.y > 40.0 and (int(e.get("shots", 0)) + 1) % 3 != 0 and pilot_hp > 0.0:
		var wk: float = 1.0 - float(e.fire_t) / AIM_WARN
		var shot: String = String(StageData.ENEMIES[e.type].get("shot", "goo"))
		var at: Vector2 = _brain_aim(e, Vector2(e.pos), 200.0 if shot == "rivet" else (230.0 if shot == "laser" else (185.0 if shot == "arc" else (170.0 if shot == "shard" else (150.0 if shot == "lava" else 135.0)))))   # (the speeds of the hover shot)
		var c := Color(1.0, 0.45, 0.35, 0.25 + 0.55 * wk)
		var r: float = 13.0 - 5.0 * wk
		draw_arc(at, r, 0.0, TAU, 20, c, 1.5, true)
		for k in 4:   # four ticks closing on the spot
			var d := Vector2.RIGHT.rotated(PI * 0.5 * k)
			draw_line(at + d * (r + 2.0), at + d * (r + 7.0), c, 1.5, true)

# captures (tools/dev/capture.gd CAP_CALL="_dbg_brains|sidestep"): one habit staged in the sky
func _dbg_brains(which: String) -> void:
	wave_spawn_t = 99.0
	wave_queue.clear()
	enemies.clear()
	var tough := func(id: String, at: Vector2) -> Dictionary:
		var e := _make_enemy(id, at)
		e.erase("variant")
		e.erase("shield_hp")
		e.hp_max = 9999.0
		e.hp = 9999.0
		enemies.append(e)
		return e
	match which:
		"sidestep":
			soldier_pos.x = 240.0
			for i in 3:
				var s: Dictionary = tough.call("scout", Vector2(150.0 + 90.0 * i, 450.0 + 30.0 * (i % 2)))
				s["sidestep"] = true
				s["ss_side"] = 1.0 if i != 0 else -1.0
				s["ss_lean"] = SS_LEAN * (0.4 + 0.6 * i)
		"flank":
			var m: Array = []
			for i in 5:
				m.append(tough.call("drifter", Vector2(240.0, 60.0)))
			for i in m.size():
				_flank_start(m[i], -1.0, 90.0, FIELD_W * 0.7 - i * 46.0, maxf(FLANK_GAP, float(m[i].r) * 4.5) * i / maxf(float(m[i].speed) * FLANK_PACE, 1.0))
		"leader":
			var lm: Array = []
			for i in 5:
				lm.append(tough.call("probe", Vector2(140.0 + 50.0 * i, 430.0 + absf(i - 2.0) * 30.0)))
			lm[2]["leader"] = true
			for m2 in lm:
				m2["pack"] = int(lm[2].id)
				m2["pack_left"] = LEADER_HOLD
				m2["form_t"] = 9.0
				m2["form_speed"] = 1.0
		"scatter":
			for i in 4:
				var d: Dictionary = tough.call("probe", Vector2(140.0 + 66.0 * i, 470.0 - absf(i - 1.5) * 20.0))
				d["daze_t"] = 60.0
				d["ss_v"] = (-1.0 if i < 2 else 1.0) * 140.0
		"aim":
			soldier_pos.x = 100.0
			_dbg_drift = 170.0
			_hero_prev = Vector2.INF
			_hero_v = Vector2(170.0, 0.0)
			for i in 2:
				var g: Dictionary = tough.call("gunner", Vector2(200.0 + 140.0 * i, 200.0))
				g["aim_lead"] = true
				g["fire_t"] = 0.7 + 0.25 * i
				g["shots"] = 0
		"bearer":
			for i in 3:
				tough.call("probe", Vector2(190.0 + 50.0 * i, 430.0))
			var b: Dictionary = tough.call("probe", Vector2(240.0, 490.0))
			b["plate"] = 100.0
			b["plate_max"] = 100.0
			soldier_pos.x = 240.0
	_ann_reset()   # no new-enemy card over the picture

func _spawn_formation(half: float = 0.0) -> void:   # half: -1 = the left half of the sky, 1 = the right, 0 = anywhere
	if _heat_room(1) <= 0:   # HEAT: a full sky (a tick's second formation after the first filled it): this one waits
		return
	var id: String = wave_queue[0]
	if _rush_style(id) == "missile":   # ENEMY STYLES: a Dart never flies in a formation: alone, from its corner
		wave_queue.pop_front()
		_spawn(id)
		return
	var most: int = 3 if stage <= 5 else (4 if stage <= 10 else (5 if stage <= 20 else (6 if stage <= 40 else 7)))
	most = maxi(most, roundi(StageData.group_size(stage) * _crowd(CROWD_PACE)))
	most = _heat_room(most)
	var n := 0
	var i := 0
	while i < wave_queue.size() and n < most:   # the same kind, pulled from wherever it waits in the wave
		if String(wave_queue[i]) == id:
			wave_queue.remove_at(i)
			n += 1
		else:
			i += 1
	var shapes: Array = _fam_shapes(id)   # (ENEMY STYLES: each family its own shapes; every shape with them off)
	var shape: String = shapes[rng.randi() % shapes.size()]
	var ward := ""   # SENTINELS (FAMILY WAYS): Probes fly as a wedge with a Gunner tucked behind its point
	if FAMILY_WAYS and not WAYS_OFF.has("sentinel") and id == "probe" and n >= 3 and wave_queue.has("gunner") and _heat_room(n + 1) > n:   # (Heat: the escort counts against the ceiling; no room, it waits in the wave)
		ward = "gunner"
		_ways_count("escorts")
		wave_queue.remove_at(wave_queue.find("gunner"))
		shape = "vee"
	elif shape == _form_last:   # never the same shape twice running
		shape = shapes[(shapes.find(shape) + 1) % shapes.size()]
	if run_mode and Runs.eff_step(_run) <= 0 and ward == "":   # an Expedition board's FIRST row: plain lines of them (Rudy 2026-11-27), the other shapes come further up
		shape = "row"
	_form_last = shape
	var offs: Array = []
	var mid: float = (n - 1) * 0.5
	var side: float = -1.0 if rng.randf() < 0.5 else 1.0
	for k in n:
		match shape:
			"row": offs.append(Vector2((k - mid) * FORM_GAP, 0.0))
			"vee": offs.append(Vector2((k - mid) * FORM_GAP, -absf(k - mid) * FORM_GAP * 0.7))   # the point leads
			"column": offs.append(Vector2(0.0, -k * FORM_GAP))
			"stairs": offs.append(Vector2((k - mid) * FORM_GAP * side, -k * FORM_GAP * 0.6))
			_: offs.append(Vector2((k - mid) * FORM_GAP, -(mid * mid - (k - mid) * (k - mid)) * 7.0))   # an arc, the ends lead
	var reach: float = mid * FORM_GAP + 34.0
	var cx: float = rng.randf_range(minf(reach, FIELD_W * 0.5), maxf(FIELD_W - reach, FIELD_W * 0.5))
	if half != 0.0:
		cx = FIELD_W * (0.5 + 0.25 * half) + rng.randf_range(-30.0, 30.0)
	var members: Array = []
	for o in offs:
		_spawn(id, Vector2(clampf(cx + float(o.x), 24.0, FIELD_W - 24.0), 60.0 + float(o.y)))
		members.append(enemies[-1])
		if ward != "":
			enemies[-1]["form_t"] = ESCORT_HOLD
	if ward == "" and not (run_mode and Runs.eff_step(_run) <= 0):
		_brains_formation(members, half)   # ENEMY BRAINS: a flanking line, a pack with a leader, a bearer in front
	if STYLES and ward == "" and StageData.family_of(id) == 1:   # ENEMY STYLES: a Scrap line holds rigid, then its machines leave one by one
		for k in members.size():
			members[k]["form_t"] = float(members[k].get("form_t", 0.0)) + FORM_STAGGER * k
	if ward != "":   # the escorted one: behind the point, inside the wedge; the wedge holds much longer than a plain formation
		_spawn(ward, Vector2(clampf(cx, 24.0, FIELD_W - 24.0), 60.0 - FORM_GAP * 0.95))
		enemies[-1]["form_t"] = ESCORT_HOLD
		enemies[-1]["form_speed"] = float(enemies[-2].speed)   # one pace while it holds, so the wedge stays closed round it

func _spawn_step(delta: float) -> void:
	if _preview:
		return
	if wave_queue.is_empty():
		return
	if _sp_hold():   # SET-PIECES: no new bug in the hush, nor while the swarm ring closes
		return
	wave_spawn_t -= delta
	if wave_spawn_t <= 0.0:
		if heat > 0 and enemies.size() >= _field_top():   # HEAT: a full sky waits (the frame-rate ceiling, below)
			wave_spawn_t = 0.5
			return
		wave_spawn_t = (StageData.spawn_gap(stage) / (_crowd(CROWD_PACE) * _heat_n())) if enemies.size() < _field_cap() else 2.4
		wave_spawn_t *= _sp_thin()   # SET-PIECES: thinner while the meteors fall and the firing line fires
		if not _sp.is_empty():
			_ways_count("sp_spawns_" + String(_sp.ph))   # (the smoke and the simulator count them: never one in the hush)
		if FORMATIONS and stage >= 2 and not _is_boss_id(String(wave_queue[0])) and String(wave_queue[0]) != "crate":
			# from planet 2 two formations come at once, one on each side: you cannot cover both from one spot
			var two: bool = stage >= 11 and wave_queue.size() > 6
			var first: float = -1.0 if rng.randf() < 0.5 else 1.0
			_spawn_formation(first if two else 0.0)
			if two and not wave_queue.is_empty() and not _is_boss_id(String(wave_queue[0])) and String(wave_queue[0]) != "crate":
				_spawn_formation(-first)
				wave_spawn_t *= 1.4
			return
		# arrive in small groups so the sky fills (one at a time in stage 1)
		var n: int = mini(_heat_room(roundi(StageData.group_size(stage) * _crowd(CROWD_PACE))), wave_queue.size())
		for i in n:
			var id: String = wave_queue.pop_front()
			_spawn(id)
			if _is_boss_id(id):
				break

func _pilot_motion(delta: float) -> void:
	_hc_motion(delta)   # HERO CHIPS: Steady Aim's clock
	if dragging or idle_aiming or _firing_up:
		gun_raise = minf(1.0, gun_raise + delta * 6.0)
	else:
		gun_raise = maxf(0.0, gun_raise - delta * 6.0)
	var dx: float = soldier_pos.x - prev_soldier_x
	prev_soldier_x = soldier_pos.x
	if dragging and dx > 0.8:
		facing = -1.0
	elif dragging and dx < -0.8:
		facing = 1.0
	elif not dragging and idle_aiming:
		facing = -1.0 if cos(idle_aim_ang) > 0.05 else (1.0 if cos(idle_aim_ang) < -0.05 else facing)
	facing_s = move_toward(facing_s, facing, delta * 8.0)
	bank_smooth = lerpf(bank_smooth, clampf(dx * 0.02, -0.30, 0.30), minf(1.0, delta * 10.0))
	draw_bank = bank_smooth
	gun_sway = lerpf(gun_sway, clampf(dx * 0.025, -0.55, 0.55), minf(1.0, delta * 8.0))
	gun_recoil = gun_recoil * exp(-delta * 12.0)
	if _rig_view:
		var rig_aim: float = -PI / 2.0 - 0.3          # no target: rifle held up, like Luna's reference
		if dragging or _firing_up:
			rig_aim = -PI / 2.0 + gun_sway - draw_bank
		elif idle_aiming:
			rig_aim = idle_aim_ang
		var a: float = 1.0
		if inv_t > 0.0:
			a = lerpf(1.0, 0.55 + 0.45 * absf(cos(time_alive * PI * 4.0)), smoothstep(0.0, 0.3, inv_t))
		# his head turns to the nearest bug above him (HeroFight)
		var near_d := 420.0 * 420.0
		_rig_view.fstate.look = Vector2.INF
		for e in enemies:
			var ed: float = (e.pos as Vector2).distance_squared_to(soldier_pos)
			if ed < near_d and e.pos.y < soldier_pos.y - 20.0:
				near_d = ed
				_rig_view.fstate.look = e.pos
		_rig_view.update(delta, soldier_pos + Vector2(0, sin(time_alive * 4.0) * 2.5), rig_aim, draw_bank / 0.3,
			clampf(1.0 - vy_smooth / 260.0, 0.35, 1.9), vy_smooth, a)
		# Aegis: light hugging his outline (brighter with the 2nd Aegis, flares when he is hit)
		var lv_a := int(card_levels.get("aegis", 0))
		_rig_view.shield = 0.0 if lv_a <= 0 else minf(0.55 + 0.25 * lv_a + _aegis_flash + 0.6 * smoothstep(0.0, 0.3, inv_t), 1.6)
		_rig_view.shield_form = minf(_rig_view.shield_form + delta * 1.6, 1.0)

# ------------------------------------------------------------------ aiming and shooting

func _wanted_pose() -> String:
	return PilotSprite.pose_for(dragging or _firing_up, draw_bank, Vector2(cos(idle_aim_ang), sin(idle_aim_ang)), idle_aiming)

func _current_pose() -> String:
	return anim.pose()

func _flipped(_pose: String) -> bool:
	# aim frames mirror with facing; lean_1/lean_2 mirror when they stand in for the right lean
	var p := anim.pose()
	if p.begins_with("aim"):
		return facing_s < 0.0
	return anim.mirrored()

func _muzzle_world() -> Vector2:
	if _rig_view:
		return _rig_view.muzzle()
	var pose := _current_pose()
	return soldier_pos + PilotSprite.muzzle(pose, PILOT_HEIGHT, _flipped(pose)).rotated(-draw_bank * 0.6)

# the barrel of one gun of two (0 right, 1 left, -2 = the one that just fired): what shows ON a gun after a shot
# (Blaze's flame cones, the hot muzzle, a burst's next bolt) sits on the gun that fired; the Railshot beam keeps
# to the right gun so it does not hop between his hands
func _muzzle_at(which: int) -> Vector2:
	if _rig_view:
		return _rig_view.muzzle_of(which)
	return _muzzle_world()

func _kick(v: float) -> void:
	gun_recoil = v
	if _rig_view:
		# the weapon has weight: a slow, heavy weapon kicks harder than a rapid one
		_rig_view.fire(v * clampf(0.55 + float(_weapon().get("interval", 0.25)) * 1.8, 0.7, 2.2))

# Stage won (Rudy, dev108): the last pickups fly in, then he turns to the sky and blasts
# off the top of the screen, and only then does Stage Cleared show.
func _update_outro(delta: float) -> void:
	_outro_t += delta
	dragging = false
	if _outro_lift < 0.0 and _outro_t < 1.3 and not gems.is_empty():
		_vacuum_t = maxf(_vacuum_t, 0.2)   # STAGE WON: everything left flies to him first, then he lifts off (Rudy 2026-12-02)
		return
	if _outro_lift < 0.0:
		# no vacuum show at the end of a stage (Rudy, dev209: pointless, the cards reset anyway):
		# coins and parts still on screen are counted at once, gems vanish, and he lifts off
		var left_coins := 0.0
		for g in gems:
			if g.has("part"):
				_parts_got[g.part] = int(_parts_got.get(g.part, 0)) + 1
			elif g.get("coin", false):
				left_coins += float(g.get("value", 1.0)) * _coin_mult
		gems.clear()
		if left_coins > 0.0:
			_coins_f += left_coins
			coins_earned = int(_coins_f)
			_float_text(soldier_pos + Vector2(0, -44), "+%d" % int(left_coins), Color(1.0, 0.85, 0.35))
		_outro_lift = _outro_t
	var k: float = _outro_t - _outro_lift
	soldier_pos.x = lerpf(soldier_pos.x, FIELD_W * 0.5, minf(1.0, delta * 3.0))
	soldier_pos.y -= (80.0 + 900.0 * k * k) * delta   # slow lift-off, then a rush upward
	if k < 0.05:
		_burst(soldier_pos + Vector2(0, 30), 24.0, Color(0.55, 0.85, 1.0), 14)
		_announce("clear", [[Vector2(FIELD_W * 0.5, FIELD_H * 0.35), "STAGE CLEAR", Color(0.75, 0.97, 1.0)]])   # (clears the queue, shows at once, once)
	if soldier_pos.y < -90.0 or k > 2.2:
		_outro_t = -1.0
		_outro_lift = -1.0
		_end_run(true)

# MANUAL and AUTO (Rudy's queue 32, built 2026-11-10 after the sweep in REVIEW-2026-11-10.md: with
# the old rule, lifted finger = full auto-aim, a phone lying on the table won stages 1-30).
#   MANUAL (AUTO off): he fires straight up at full rate, finger down or not. A bolt bends to a bug
#     that is nearly above him (ASSIST), so lining up feels good on a thumb. Standing still no
#     longer aims for you: you fly under what you want dead.
#   AUTO on, finger up: the autopilot aims for him at AUTO_FIRE of the rate and dodges like a
#     person (_auto_pilot: a quarter second to react, a bit under half its dodges missed: AI_MISS), so a hand on
#     the screen beats it. A finger down takes over at once; lifting it hands back.
const AUTO_FROM := 3      # AUTO unlocks once this stage is cleared (the first stages teach flying)
static var AUTO_FIRE := 0.75      # AUTO's share of the fire rate (a dial for the simulator: SIM_AUTO_FIRE)
static var AUTO_LATE := 0.65      # (was 0.70; difficulty pass 2 round 2: AUTO won stage 60 as often as the hand player, 38 vs 39 of 48) the share from stage 45 on; it slides down from AUTO_FIRE after stage 30 (SIM_AUTO_LATE). See REVIEW-auto-late.md
static var AUTO_LEVEL := 0.0      # how much of the hero-level "auto fire" bonus (+1% a level) AUTO gets: 1 = all (the old rule: a Lv.50 hero fired at 112% on AUTO), 0 = none (SIM_AUTO_LEVEL)
static var AUTO_CONE := 1.2       # AUTO aims only at bugs within this many radians either side of straight up; 1.2 = anywhere (SIM_AUTO_CONE)
const ASSIST := 0.26      # radians either side of straight up (0.16 until the turrets went: alone, the manual bot lost stage 30 that AUTO won)

func _auto_open() -> bool:
	return stage_unlocked > AUTO_FROM or DevTools.on

# the bug a straight-up bolt should bend to: the one closest to his line of fire, inside ASSIST
func _assist_target(from: Vector2, up_ang: float, speed: float, cone := ASSIST) -> Dictionary:
	var best := {}
	var best_off := cone
	for e in enemies:
		if e.pos.y < 100.0 or e.pos.y > from.y - 20.0:
			continue
		var lead: Vector2 = e.pos + e.vel * (from.distance_to(e.pos) / speed) * aim_lead_accuracy
		var a: float = (lead - from).angle()
		var off: float = absf(angle_difference(up_ang, a))
		if off < best_off:
			best_off = off
			best = {"ang": a, "id": e.id, "pos": e.pos, "vel": e.vel}
	return best

func _aim_and_fire(delta: float) -> void:
	idle_aiming = false
	_firing_up = false
	var weapon: Dictionary = _weapon()
	var muzzle_base := _muzzle_world()
	var auto: bool = auto_on and not dragging
	var target := _pick_aim_target(muzzle_base) if auto else {}
	if AUTO_CONE < 1.2 and not target.is_empty() and absf(angle_difference(-PI / 2.0, (Vector2(target.pos) - muzzle_base).angle())) > AUTO_CONE:
		target = _assist_target(muzzle_base, -PI / 2.0, float(weapon.speed), AUTO_CONE)   # the nearest bug is off to the side: only one inside the cone will do
	if not target.is_empty():
		var flight_t: float = muzzle_base.distance_to(target.pos) / float(weapon.speed)
		var lead_pos: Vector2 = target.pos + target.vel * flight_t * aim_lead_accuracy
		aim_goal = clampf((lead_pos - muzzle_base).angle(), -PI / 2.0 - 1.2, -PI / 2.0 + 1.2)
	if auto and not target.is_empty():
		idle_aiming = true
		idle_aim_ang = _turn_toward(idle_aim_ang, aim_goal, aim_turn_speed * delta)
	else:
		idle_aim_ang = -PI / 2.0 + gun_sway
	fire_timer -= delta
	# follow-up bolts of a burst
	if burst_left > 0:
		burst_timer -= delta
		if burst_timer <= 0.0:
			burst_timer = 0.07
			burst_left -= 1
			_kick(0.9)
			_fire(_muzzle_at(-2) + burst_dir * 4.0, burst_dir, burst_tid, _burst_pierce and burst_left == 0)
	var interval: float = float(weapon.interval) / (fire_rate_mult * (1.12 if _bcards.has("arc_tether") and _near_base() else 1.0))
	if burst_count > 1:
		# BURST FIRE BY CLASS (the card rework): the pistol taps again and again, the twins throw their extra
		# balls together, the rifle s stream simply surges, the launcher adds small shells to each shot
		match _shot_shape:
			"stream":
				interval *= (1.0 + _burst_pen * (burst_count - 1)) / float(burst_count)
			"boulder":
				pass
			_:
				interval *= 1.0 + _burst_pen * (burst_count - 1)
	if _ult_live > 0.0:
		interval *= 0.7 if _ult_kind == "phase" else (0.4 if _ult_kind == "volley" else 1.0)   # Phase Storm / Volley (hero abilities); Night Watch and Mirror Image keep his own pace
	if _overdrive and fmod(time_alive, 8.0) < 3.0:
		interval *= 0.5   # Rapid Pulse overcharged: overdrive window
	if auto:
		if idle_aiming and fire_timer <= 0.0 and not target.get("doomed", false) and absf(angle_difference(idle_aim_ang, aim_goal)) <= aim_ready_angle:
			_ks_pace = interval * idle_fire_ratio / (lerpf(1.0, idle_power, AUTO_LEVEL) * lerpf(AUTO_FIRE, AUTO_LATE, clampf((stage - 30) / 15.0, 0.0, 1.0)))   # (Hot Barrel measures a break against this pace)
			fire_timer = (maxf(fire_timer, -delta) if FIRE_CARRY else 0.0) + _ks_pace   # (the overshoot carried, at most a frame: see the manual shot below)
			_kick(1.0)
			var shot_ang := idle_aim_ang + rng.randf_range(-aim_error, aim_error)
			var d2 := Vector2(cos(shot_ang), sin(shot_ang))
			_fire(muzzle_base + d2 * 4.0, d2, int(target.get("id", -2)))
			burst_left = ((burst_count - 1) if (_shot_shape == "pellet" or _shot_shape == "lance") else 0) + maxi(int(weapon.get("burst", 1)) - 1, 0)   # (Nyx s rifle fires in bursts of its own: "burst")   # only the pistol (and the sniper rifle) fires its burst one after another
			burst_timer = 0.07
			burst_dir = d2
			burst_tid = int(target.get("id", -2))
		return
	# manual: straight up, ONLY while a finger is down (Rudy, dev265 playtest: lifting the finger stops the fire)
	_firing_up = dragging
	if _firing_up and fire_timer <= 0.0:
		var ang: float = -PI / 2.0 + gun_sway - draw_bank
		var tid := -2
		var help := _assist_target(muzzle_base, ang, float(weapon.speed))
		if _shot_shape == "lance" and help.is_empty() and fire_timer > -0.45:
			return   # the sniper holds his round up to half a second for a bug to cross his sights (one round a second is too dear to throw at the empty sky)
		_ks_pace = interval
		fire_timer = (maxf(fire_timer, -delta) if FIRE_CARRY else 0.0) + interval   # FIRE PACE (2026-12-03): the time past the shot is carried (at most one frame), so the pace is the same at 30, 60 or 120 fps and at x2 speed
		_kick(1.0)
		if not help.is_empty():
			ang = float(help.ang)
			tid = int(help.id)
		var dir := Vector2(cos(ang), sin(ang))
		_fire(muzzle_base + dir * 4.0, dir, tid)
		burst_left = ((burst_count - 1) if (_shot_shape == "pellet" or _shot_shape == "lance") else 0) + maxi(int(weapon.get("burst", 1)) - 1, 0)
		burst_timer = 0.07
		burst_dir = dir
		burst_tid = tid

# The autopilot's hands (AUTO on, no finger down). It decides four times a second, misses about one
# decision in two (AI_MISS), slides out of the way of shots and diving bugs, and when nothing is near it
# drifts to pickups. Never as sharp as a player: that is the point.
const AI_SPEED := 420.0
static var AI_MISS := 0.45   # the share of its decisions the autopilot misses (SIM_AI_MISS); was 0.3: after the dodge fixes AUTO came level with the hand player (difficulty pass 2, round 2)
static var AI_BEAT := 0.25   # seconds between its decisions (SIM_AI_BEAT)
var _ai_t := 0.0
var _ai_x := -1.0          # where it is sliding to (-1 = staying put)
var _ai_gem := false
var _ai_hunt := false          # the autopilot is flying under a bug (unhurried)
const AI_HUNT_SPEED := 170.0

# how near the nearest threat comes in the next 0.7 s while he slides toward target_x.
# (Performance pass 2026-11-30: one decision asks this up to 23 times, and each time it walked every bug
# and every shot fifteen times through dictionaries and helper calls: a stall of several frames, four
# times a second, whenever AUTO was under fire. The answer is the same number as before; the shots and
# bugs are now listed once a decision (_ai_fresh), and one that cannot come nearer than the nearest threat
# found so far is passed over.)
var _ai_fresh := false
var _ai_p := PackedVector2Array()
var _ai_v := PackedVector2Array()
var _ai_o := PackedFloat32Array()   # what is taken off the distance (the size of the thing)
var _ai_far := PackedFloat32Array() # the most it and he can close on each other in 0.7 s
var _ai_marks: Array = []
# ENEMY STYLES, AUTO (ENEMY-VARIETY-PLAN.md section 5): a Spitter's lob is harmless in the air and does not fly
# straight, so it is left out of the straight-line guess; its landing spot is a mark instead (the shadow ring a
# person sees): where it lands and in how many seconds
var _ai_lob_at := PackedVector2Array()
var _ai_lob_in := PackedFloat32Array()

# a lob's landing as a threat to him at p, k decision steps (0.05 s each) from now: only the step nearest its landing
# counts (before it he may stand there, after it the splash is gone), and a landing more than a breath past the
# 0.7 s he looks ahead counts at his last step. (Read by the autopilot and the test player of balance_sim alike.)
func _lob_threat(p: Vector2, k: int, at: Vector2, land_in: float) -> float:
	if land_in > 1.3 or k != mini(roundi(land_in / 0.05), 14):
		return 9999.0
	return p.distance_to(at) - LOB_R - 6.0 + 24.0   # (inside the splash and a little margin: not safe; under 24 he dodges)

# a diving bug is a little bigger to keep clear of: once it has left its cruise. Any family's diver with the styles
# on (the Stinger between darts, the Dart on its curve, an escort hunting); the Hive's alone with them off (as before)
func _ai_diver(e: Dictionary) -> bool:
	if not STYLES:
		return String(e.type) == "diver"
	return e.has("esc") or (StageData.ENEMIES.has(e.type) and _is_diver(e))

# the hunt's height of a bug: a Junk Bolt being pulled to a machine counts REB_HUNT lower, so he goes for it first
# (shoot the bolt and no Mite is built)
const REB_HUNT := 120.0
func _hunt_y(e: Dictionary) -> float:
	if time_alive - float(e.get("pull_t", -9.0)) < 0.1:
		return float(e.pos.y) + REB_HUNT
	return float(e.pos.y)

func _ai_threat(p0: Vector2, target_x: float) -> float:
	if not _ai_fresh:
		_ai_fresh = true
		_ai_p.clear()
		_ai_v.clear()
		_ai_o.clear()
		_ai_far.clear()
		_ai_lob_at.clear()
		_ai_lob_in.clear()
		var slide := AI_SPEED * _move_mult   # (difficulty pass 2: the slide is x his build, 336-525 px/s, not a flat 420)
		for eb in enemy_bullets:
			if String(eb.get("kind", "")) == "lob":   # ENEMY STYLES: a lob is a mark where it lands, never a straight shot
				_ai_lob_at.append(eb.to)
				_ai_lob_in.append(float(eb.lT) - float(eb.lt))
				continue
			if String(eb.get("kind", "")) == "msl" and float(eb.get("fuel", 0.0)) <= 0.0:
				continue   # HOMING MISSILES: a tumbling one is harmless
			var wide := CRES_W * 0.5 if String(eb.get("kind", "")) == "crescent" else (MSL_AI_OFF if String(eb.get("kind", "")) == "msl" else 0.0)   # the Monolith's crescent is a wide bar, not a point (it flew into it); a missile turns after him: give it room
			_ai_p.append(eb.pos)
			_ai_v.append(eb.vel)
			_ai_o.append(wide)
			_ai_far.append((Vector2(eb.vel).length() + slide) * 0.7 + 1.0 + wide)
		for e in enemies:
			var off := 8.0 if (_ai_diver(e) and e.state != "fly") else (6.0 if not _is_boss(e) else -1.0)
			if off < 0.0:
				continue
			if e.has("lane"):
				off = MET_R   # SET-PIECES: a meteor is a big rock, not a bug
			_ai_p.append(e.pos)
			_ai_v.append(e.vel)
			_ai_o.append(off)
			_ai_far.append((Vector2(e.vel).length() + slide) * 0.7 + 1.0)
		_ai_marks = _boss_marks()   # a boss's target mark that has stopped following him: the shot is coming there
	var worst := 9999.0
	var xs := PackedFloat32Array()
	for k in 15:
		var p := Vector2(move_toward(p0.x, target_x, AI_SPEED * _move_mult * (0.05 * k)), p0.y)
		xs.append(p.x)
		for s in _strikes:   # a planet hazard about to land: inside its circle is not safe
			if float(s.t) < 1.3:
				worst = minf(worst, p.distance_to(s.pos) - STRIKE_R + 24.0)
		worst = minf(worst, _ways_threat(p, 0.05 * k))   # FAMILY WAYS: a Nimbus about to strike
		worst = minf(worst, _thorn_threat(p, 0.05 * k))   # a Thornwing's wall of poison: be in its gap
		worst = minf(worst, _spot_threat(p, k))   # SPOTTERS: a target circle about to land
		worst = minf(worst, _sp_threat(p, k))   # SET-PIECES: the ring's Scouts, a meteor lane's circle, a beam
		for m in _ai_marks:
			worst = minf(worst, p.distance_to(m) - BOSS_MARK_R)
		for j in _ai_lob_at.size():   # ENEMY STYLES: a lob about to land on its shadow
			worst = minf(worst, _lob_threat(p, k, _ai_lob_at[j], _ai_lob_in[j]))
	for i in _ai_p.size():
		var q: Vector2 = _ai_p[i]
		var off: float = _ai_o[i]
		if q.distance_to(p0) - off - _ai_far[i] > worst:
			continue   # too far to matter in 0.7 s
		var v: Vector2 = _ai_v[i]
		for k in 15:
			worst = minf(worst, (q + v * (0.05 * k)).distance_to(Vector2(xs[k], p0.y)) - off)
	return worst

func _auto_pilot(delta: float) -> void:
	_ai_t -= delta
	if _ai_t <= 0.0:
		_ai_t = AI_BEAT
		if rng.randf() > AI_MISS:   # (a missed beat keeps doing what it was doing)
			var p := soldier_pos
			_ai_fresh = false   # (the threat list is built again for this decision)
			var here := _ai_threat(p, p.x)
			_ai_x = -1.0
			_ai_gem = false
			_ai_hunt = false
			if here < 24.0:
				var best_d := here
				for i in range(-10, 11):
					var tx := clampf(p.x + i * 18.0, 30.0, FIELD_W - 30.0)
					var d := _ai_threat(p, tx) - absf(tx - p.x) * 0.02 - absf(tx - FIELD_W * 0.5) * 0.01
					if d > best_d:
						best_d = d
						_ai_x = tx
			elif _sp_goal_x() >= 0.0:   # SET-PIECES: the swarm ring: out to the gap's side (he has read the drifting arc)
				_ai_x = _sp_goal_x()
			elif here > 90.0:
				var bd := 170.0
				for g in gems:
					var dg: float = g.pos.distance_to(p)
					if dg < bd and g.pos.y < BASE_Y - 90.0:
						bd = dg
						_ai_x = g.pos.x
						_ai_gem = true
			# nothing to dodge, no gem in reach: he HUNTS (Rudy, dev265: "he doesn't really move across the screen").
			# He flies under the lowest bug, the one nearest the base, if the way there is safe.
			if _ai_x < 0.0 and here > 60.0:
				var low_y := -1.0
				var low_x := -1.0
				var low_e: Dictionary = {}
				for e in enemies:
					var hy: float = _hunt_y(e)   # (ENEMY STYLES: a bolt being pulled to a machine counts lower: he shoots it first)
					if hy > low_y and e.pos.y > 30.0 and e.pos.y < BASE_Y - 60.0 and String(e.type) != "crate":
						low_y = hy
						low_x = e.pos.x
						low_e = e
				# a bearer's plate (enemy brains): he flies beside it, not under it (the plate eats his bolts)
				var under_plate := false
				for pe in _plated:
					if float(pe.get("plate", 0.0)) > 0.0 and float(pe.hp) > 0.0 and absf(float(pe.pos.x) - p.x) < _plate_half(pe):
						under_plate = true
				if not low_e.is_empty() and float(low_e.get("plate", 0.0)) > 0.0:
					var off: float = _plate_half(low_e) + 16.0
					var sd: float = 1.0 if p.x >= low_x else -1.0
					if low_x + off * sd > FIELD_W - 30.0 or low_x + off * sd < 30.0:
						sd = -sd
					low_x += off * sd
				if low_x >= 0.0 and (absf(low_x - p.x) > 36.0 or under_plate):
					var hx := clampf(low_x, 30.0, FIELD_W - 30.0)
					if _ai_threat(p, hx) > 50.0:
						_ai_x = hx
						_ai_hunt = true
	if _ai_x >= 0.0:
		var step := (AI_HUNT_SPEED if _ai_hunt else (AI_SPEED if not _ai_gem else 220.0)) * delta * _move_mult
		_drag_by(Vector2(clampf(_ai_x - soldier_pos.x, -step, step) / maxf(_move_mult, 0.1), 0.0))   # (_drag_by multiplies by his build again: no overshoot)
		if absf(_ai_x - soldier_pos.x) < 2.0:
			_ai_x = -1.0
	var gy := _sp_goal_y()   # SET-PIECES: the swarm ring's gap is at the ring's middle height
	if gy >= 0.0:
		var vs: float = AI_SPEED * delta * _move_mult
		_drag_by(Vector2(0.0, clampf(gy - soldier_pos.y, -vs, vs) / maxf(_move_mult, 0.1)))

func _toggle_auto() -> void:
	if not _auto_open():
		_float_text(Vector2(130.0 if _lefty else FIELD_W - 130, _auto_rect().position.y - 14.0), "AUTO unlocks after stage %d" % AUTO_FROM, Color(0.75, 0.82, 0.92))
		return
	auto_on = not auto_on
	_ai_x = -1.0
	Sfx.play("tap")
	_write_save({"auto_play": auto_on, "auto_hinted": true})   # (found: its first-fight ring stops)
	_auto_hint = false
	_float_text(Vector2(90.0 if _lefty else FIELD_W - 90, _auto_rect().position.y - 14.0), "AUTO ON" if auto_on else "MANUAL", Color(0.31, 0.88, 1.0) if auto_on else Color(1.0, 0.85, 0.4))
	queue_redraw()

# bottom right, above the base (Rudy): a thumb reaches it without covering the fight
func _auto_rect() -> Rect2:
	return Rect2(12.0 if _lefty else FIELD_W - 62.0, BASE_Y - 196.0, 50.0, 50.0)   # left-handed: the two buttons swap sides

func _draw_auto_btn() -> void:
	var r := _auto_rect()
	if _auto_btn:
		_auto_btn.position = r.position - Vector2(4, 4)
	var open := _auto_open()
	if _auto_btn:
		_auto_btn.visible = open
	if not open:
		return   # NOTHING VISIBLE-BUT-LOCKED in the first fights (first-hour audit): it appears when it opens
	var cy := Color(0.31, 0.88, 1.0)
	_hc.draw_style_box(UIKit.pill(Color(0.055, 0.09, 0.157, 0.86) if not auto_on else Color(0.07, 0.2, 0.3, 0.92), 16, Vector2.ZERO), r)
	var c := r.get_center()
	if auto_on:
		# a ring that turns while the autopilot has him
		var a0 := time_alive * 2.2
		_hc.draw_arc(c, 21.0, a0, a0 + PI * 1.3, 24, Color(cy, 0.9 if not dragging else 0.3), 2.0, true)
	else:
		# LOCKED AND OPEN LOOKED THE SAME (first-30-minutes review): open = a cyan ring and white letters.
		# THE FIRST FIGHT WITH IT OPEN (sweep 2026-12-02; it was five seconds of the fights to stage 6, easy to miss): a
		# soft ring breathes out from it the whole fight, until it is tapped (_auto_hint; save "auto_hinted" after it)
		_hc.draw_arc(c, 21.0, 0.0, TAU, 32, Color(cy, 0.55) if open else Color(1, 1, 1, 0.07), 1.5, true)
		if _auto_hint:
			var pk: float = fposmod(time_alive, 1.6) / 1.6
			_hc.draw_arc(c, 21.0 + 14.0 * pk, 0.0, TAU, 32, Color(cy, 0.5 * (1.0 - pk) * (1.0 - pk)), 2.0, true)
	_hc.draw_string(title_font, Vector2(r.position.x, c.y + 4.5), "AUTO", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, cy if auto_on else Color(1, 1, 1, 0.95 if open else 0.3))

func _fire(origin: Vector2, dir: Vector2, target_id: int = -2, pierce: bool = false) -> void:
	var w: Dictionary = _weapon()
	# THE FEEL OF FIRING (Shots.FEEL): each class has its own sound, flash at the barrel and shake
	var feel: Dictionary = Shots.feel(_shot_shape)
	Sfx.play(String(feel.snd), rng.randf_range(0.95, 1.05))
	if float(feel.flash) > 0.0:
		var fcol: Color = Shots.colours(_shot_key)[1]
		_fx_add("impact", origin + dir * 6.0, float(feel.flash), 0.11, rng.randf() * TAU, 1.5, fcol.lerp(Color.WHITE, 0.35))
	shake = maxf(shake, float(feel.shake))
	var count: int = int(w.projectiles) + extra_projectiles
	var spread: float = float(w.spread) + 0.18 * extra_projectiles
	var burst_extra := 0   # Burst Fire on the twins: the extra balls leave together, side by side
	if burst_count > 1 and _shot_shape == "ball":
		burst_extra = burst_count - 1
		count += burst_extra
		spread = maxf(spread, 0.11 * float(count - 1))
	# level milestones: the twins' third shot every other volley, the Blizzard fan every 10th
	_volley_n += 1
	if _hq_k == HeroQuests.CODE_SHOTS and not _echo:   # HERO QUESTS: Rook's shots, Tundra's ice shells
		_hq_n += 1
	if int(w.get("extra_every", 0)) > 0 and _volley_n % int(w.extra_every) == 0:
		count += 1
		spread = maxf(spread, 0.14)
	if int(_steps.get("fan_every", 0)) > 0 and _volley_n % int(_steps.fan_every) == 0:
		count = maxi(count, int(_steps.fan))
		spread = maxf(spread, 0.55)
	var hot := _ks_hot()   # the Research Tree: Hot Barrel
	var main_nb: Dictionary = {}   # the volley's own last main shot (side shots and shells copy THIS, not whatever was appended last)
	for i in count:
		var off := 0.0
		if count > 1:
			off = lerpf(-spread * 0.5, spread * 0.5, float(i) / float(count - 1))
		_shot_n += 1
		# Heavy Bolts overcharged: every 6th bolt is a big one that hits 3x
		var crit: bool = (_crit6 and _shot_n % 6 == 0) or (int(w.get("charge", 0)) > 0 and _shot_n % int(w.charge) == 0)   # the Pistol's charged shot
		var w_charged: bool = int(w.get("charge", 0)) > 0 and _shot_n % int(w.charge) == 0 and not (_crit6 and _shot_n % 6 == 0)   # the weapon's own charged bolt
		var lucky: bool = rng.randf() < _crit_rate or _evo_forge()   # a critical hit (crit rate / crit damage); War Forge: every 12th for sure
		if int(_steps.get("sure_every", 0)) > 0 and _shot_n % int(_steps.sure_every) == 0:   # the sniper rifle s Lv.30 chip: every 3rd round a sure crit
			lucky = true
		if _shot_shape == "lance" and i == 0 and _rig_view:
			_rig_view.fire(2.6)   # a sniper round throws him back harder than anything else he carries
		# Railstorm fusion: every 4th bolt is a rail shot that pierces the whole line
		var rail: bool = false   # Railshot is a held beam now (_hevo_tick2)
		var rail_gun: bool = w.get("rail", false)   # Nightmare railgun: every bolt pierces
		if (crit or rail) and i == 0 and _rig_view:
			_rig_view.fire(1.6)   # a charged or rail shot shoves him back harder
		if w_charged and i == 0:   # the pistol's charged shot: a rising note and a bigger flash
			Sfx.play("shot_charge", rng.randf_range(0.97, 1.03))
			_fx_add("impact", origin + dir * 6.0, float(feel.flash) * 1.9, 0.16, rng.randf() * TAU, 1.7, Color.WHITE)
		bullets.append({"pos": origin, "vel": dir.rotated(off) * float(w.speed) * (1.4 if rail else 1.0),
			"dmg": float(w.damage) * damage_mult * (1.3 if _ult_live > 0.0 and _live_ups >= 2 and _ult_kind != "constel" and _ult_kind != "glacier" else 1.0) * ((float(w.get("charge_mult", 3.0)) if w_charged else 3.0) if crit else 1.0) * (2.0 if rail else 1.0) * (_crit_dmg if lucky else 1.0) * hot,
			"r": float(w.hit_radius), "tid": target_id, "col": "cyan", "big": w.get("big", false) or crit or rail or lucky,
			"pierce": pierce or rail or rail_gun or (w_charged and bool(w.get("charge_pierce", false))) or (_ult_live > 0.0 and (_ult_kind == "phase" or _ult_kind == "watch" or (_live_ups >= 3 and _ult_kind == "volley"))) or (_pierce5 and _shot_n % maxi(_pierce_every, 2) == 0) or (_mastery_pierce > 0 and _shot_n % _mastery_pierce == 0), "hits": [],
			"spark": chain_level if chain_level > 0 and _shot_n % _chain_every == 0 else (1 if int(w.get("spark_every", 0)) > 0 and _shot_n % int(w.spark_every) == 0 else 0), "pierce_left": (1 if _lab_pierce > 0.0 and rng.randf() < _lab_pierce else 0) + pierce_level + (int(w.get("pierce1", 0)) if _hk == "" else 0),
			"frost": frost_level > 0 or (bool(w.get("frost", false)) and _stream_fx == "slow"), "rail": rail or rail_gun, "lucky": lucky,
			"shape": _shot_shape, "sn": _shot_n, "born": time_alive, "lane": i, "burn": (bool(w.get("frost", false)) and _stream_fx == "burn") or int(_steps.get("burn_hit", 0)) > 0,
			"splash_share": float(w.get("splash_share", 0.6)), "fslow": float(w.get("frost_slow", 0.0)),
			"charged": w_charged, "splash_slow": float(w.get("splash_slow", 0.0)),
			"burn_x": float(w.get("burn_x", 1.0)), "leap": int(w.get("leap_every", 0)) > 0 and _shot_n % int(w.leap_every) == 0,
			"freeze": int(w.get("freeze_every", 0)) > 0 and _shot_n % int(w.freeze_every) == 0,
			"splash": float(w.get("splash", 0.0)), "ttl": (float(w.range) / float(w.speed)) if w.has("range") else 99.0,
			"weld": _weld_count if _weld_count > 0 and _shot_n % _weld_every == 0 else 0})
		# arcs from the electric stream and from milestones (Shots.STREAM_FX "arc", WeaponSteps)
		var nb: Dictionary = bullets[-1]
		main_nb = nb
		if _shot_shape == "stream" and _stream_fx == "arc" and _shot_n % int(w.get("arc_every", 6)) == 0:
			nb.spark = maxi(int(nb.spark), int(w.get("arc_n", 1)))
			nb["arc"] = true
		if _shot_shape != "stream" and int(w.get("mark_every", 0)) > 0:   # Nyx s rifle: bursts of shade blades, now and then one MARKS its bug
			if _shot_n % int(w.mark_every) == 0:
				nb["marks"] = float(w.get("mark_t", 0.5))
				nb.big = true
			nb.pierce_left = int(nb.pierce_left) + int(w.get("blade_pierce", 0))
		if w_charged and int(_steps.get("charged_spark", 0)) > 0:
			nb.spark = maxi(int(nb.spark), 1)
		# the twins' every-3rd trick by element (Shots.TWIN_TRICK): only the electric hero arcs
		if _hk != "" and _shot_shape == "ball" and int(w.get("spark_every", 0)) > 0:   # the second six: each has his OWN trick (Shots.HERO)
			if not (chain_level > 0 and _shot_n % _chain_every == 0):
				nb.spark = 0
			if _shot_n % int(w.spark_every) == 0 or int(_steps.get("trick_all", 0)) > 0:
				_hk_trick(nb)
		elif _shot_shape == "ball" and int(w.get("spark_every", 0)) > 0 and _bolt_set != "scavenger" and _shot_n % int(w.spark_every) == 0:
			if not (chain_level > 0 and _shot_n % _chain_every == 0):
				nb.spark = 0
			match _bolt_set:
				"frost":
					nb.frost = true
				"solar":
					nb.burn = true
				"void":
					nb["heal"] = 0.004
				"nightmare":
					nb["marks"] = 0.7
				_:   # energy: a sure critical hit
					if not nb.lucky:
						nb.lucky = true
						nb.big = true
						nb.dmg = float(nb.dmg) * _crit_dmg
		if _bcards.has("full_magazine") and shield > shield_max * 0.8:   # base card (Armory)
			nb.dmg = float(nb.dmg) * 1.15
		if _od_t > 0.0:   # Overdrive (card): the meter is full, every shot is a charged one
			nb.dmg = float(nb.dmg) * 2.0
			nb.big = true
			if _od_pierce:
				nb.pierce = true
		if _rico_n > 0 and (_shot_shape != "stream" or _shot_n % 3 == 0):   # Ricochet (card): the rifle bounces every 3rd shot of its stream
			nb["rico"] = _rico_n
		if _hunters and _shot_n % (10 if _shot_shape == "stream" else 4) == 0:   # Hunter Swarm (evolution): this shot is a hunter
			nb["hunter"] = true
			nb["seek"] = maxf(_seek, 4.0)
			nb["col"] = "gold"
		elif _seek > 0.0:   # Seeker (card): the shot curves toward the nearest bug ahead of it
			nb["seek"] = _seek
		if _burst_pierce and ((_shot_shape == "ball" and i >= count - burst_extra) or (_shot_shape == "stream" and burst_count > 1 and _shot_n % 4 == 0)):
			nb.pierce = true   # Burst Fire at its top level: the extra balls pierce / every 4th stream shot pierces
		_hk_shot(nb, w, i, count, dir, w_charged)   # the second six: what HIS weapon puts on the shot; their passives, cards and abilities
		_sigp_shot(nb)   # SIGNATURE POWERS: Orbit's moon round, Mirage's fox-fire copy
		_chip_shot(nb)   # WEAPON CHIPS: every Nth shot carries its chip s trick
		if int(nb.spark) > 0 and int(w.get("spark_every", 0)) > 0:
			nb.spark = int(nb.spark) + int(_steps.get("spark_add", 0))
		# Twin Trigger (Rook card): every Nth bolt brings a twin beside it
		if (_twin_every > 0 and _shot_n % _twin_every == 0) or (_perk_twin and _shot_n % 6 == 0):
			var tw: Dictionary = nb.duplicate(true)   # (this volley's main shot: a screw, wisp or split side shot appended after it used to be copied)
			tw.vel = Vector2(tw.vel).rotated(0.09)
			tw.pos = Vector2(tw.pos) + Vector2(10.0, 0.0)
			tw.dmg = float(tw.dmg) * _twin_dmg
			bullets.append(tw)
		stat_shots += 1
	# Burst Fire on the launcher: small shells beside the big one
	if burst_count > 1 and _shot_shape == "boulder" and not main_nb.is_empty():
		var big_b: Dictionary = main_nb
		for k in burst_count - 1:
			var small_b: Dictionary = big_b.duplicate(true)
			var s_side := -1.0 if k % 2 == 0 else 1.0
			small_b.vel = (dir * Vector2(big_b.vel).length() * 1.1).rotated(s_side * 0.13 * float(1 + k / 2))
			small_b.dmg = float(small_b.dmg) * (0.45 if _burst_pen > 0.3 else 0.6)
			if _storm and k == burst_count - 2:   # the shell Storm Volley added (STORM_SHELL)
				small_b.dmg = float(small_b.dmg) * STORM_SHELL
			small_b.shape = "ball"
			small_b.big = false
			small_b.splash = float(small_b.splash) * 0.6
			small_b.pierce = bool(small_b.pierce) or _burst_pierce
			small_b["lane"] = 30 + k
			bullets.append(small_b)
	# Split Shot (card): some volleys throw extra shots out to the sides
	if _split_n > 0 and not main_nb.is_empty():
		var main_b: Dictionary = main_nb
		for k in _split_n:
			# Flak Wall s own two side shots (the last two) keep their own rhythm, every FLAK_EVERY volleys,
			# whatever the Split Shot card s level (on the card s faster rhythm they did 21% of all damage)
			var flak_own: bool = _flak and k >= _split_n - FLAK_SIDES
			if _volley_n % (FLAK_EVERY if flak_own else _split_every) != 0:
				continue
			var side_b: Dictionary = main_b.duplicate(true)
			var side := -1.0 if k % 2 == 0 else 1.0
			side_b.vel = (dir * Vector2(main_b.vel).length()).rotated(side * 0.2 * float(1 + k / 2))
			side_b.dmg = float(side_b.dmg) * _split_dmg
			if flak_own:   # by weapon (EVO_CLASS)
				side_b.dmg = float(side_b.dmg) * _evo_k("flak_wall")
			side_b["lane"] = 20 + k
			if _bonds.has("mending_volley"):
				side_b["heal"] = 0.003
				side_b["mend"] = true
				_bond_flavour(side_b)
			bullets.append(side_b)
	_hc_double_tap(main_nb)   # HERO CHIPS: Double Tap
	_hk_volley(origin, dir, main_nb)   # the second six: Eight Arms, the phantoms of Mirror Image, the second moon
	# BONDS that ride on a volley
	if _bonds.has("lightning_rod") and not _echo:
		_rod_n += 1
		if _rod_n >= 10:
			_rod_n = 0
			_bond_rod()
	if _bonds.has("arsenal_volley") and not _echo and _volley_n % 4 == 0:
		_echo = true
		var vn: int = _volley_n   # the echo must not use up a count: every 4th REAL volley fires twice
		_fire(origin + Vector2(9.0, 0.0), dir, target_id, pierce)
		_volley_n = vn
		_fx_add("impact", origin + Vector2(9.0, 0.0) + dir * 10.0, 22.0, 0.14, dir.angle(), 1.5, BOND_GOLD)   # the second firing leaves the barrel gold
		_bond_sign("arsenal_volley", 1.5)
		_echo = false

func _turn_toward(current: float, goal: float, max_step: float) -> float:
	return current + clampf(angle_difference(current, goal), -max_step, max_step)

func _pick_aim_target(from: Vector2) -> Dictionary:
	var incoming := {}
	if aim_avoid_overkill:
		for bl in bullets:
			var tid: int = bl.get("tid", -2)
			if tid != -2:
				incoming[tid] = float(incoming.get(tid, 0.0)) + float(bl.get("dmg", 1.0))
	var best := {}
	var best_d := 1e9
	var best_any := {}
	var best_any_d := 1e9
	for e in enemies:
		if e.pos.y < 100.0:
			continue
		var d: float = from.distance_to(e.pos)
		if d >= best_any_d and d >= best_d:
			continue   # (performance pass: not nearer than what is already picked, so nothing below would change)
		var info := {"pos": e.pos, "vel": e.vel, "id": e.id, "doomed": e.hp - float(incoming.get(e.id, 0.0)) <= 0.0}
		if d < best_any_d:
			best_any_d = d
			best_any = info
		if not info.doomed and d < best_d:
			best_d = d
			best = info
	if best.is_empty():
		best = best_any
	elif aim_target_id != best.id:
		for e in enemies:
			if e.id == aim_target_id and from.distance_to(e.pos) <= best_d + aim_target_sticky and e.hp - float(incoming.get(e.id, 0.0)) > 0.0:
				best = {"pos": e.pos, "vel": e.vel, "id": e.id, "doomed": false}
				break
	aim_target_id = best.get("id", -2)
	return best

# ------------------------------------------------------------------ bullets, enemies, gems

func _update_bullets(delta: float) -> void:
	var live: Array = []
	var bounced: Array = []   # Ricochet bolts made this frame
	for b in bullets:
		# drone missiles steer toward their target
		if b.has("homing"):
			for e in enemies:
				if int(e.id) == int(b.homing):
					var want: Vector2 = (Vector2(e.pos) - Vector2(b.pos)).normalized() * 300.0
					b.vel = Vector2(b.vel).lerp(want, minf(1.0, delta * 4.0))
					break
		if float(b.get("seek", 0.0)) > 0.0:   # Seeker: turn toward the nearest bug ahead, a little each frame
			var s_best = null
			var s_d := 240.0
			for e in enemies:
				var s_v: Vector2 = Vector2(e.pos) - Vector2(b.pos)
				if s_v.y < 20.0 and s_v.length() < s_d and float(e.hp) > 0.0:
					s_d = s_v.length()
					s_best = e
			if s_best != null:
				var s_vel: Vector2 = b.vel
				var s_max: float = float(b.seek) * delta
				b.vel = s_vel.rotated(clampf(s_vel.angle_to(Vector2(s_best.pos) - Vector2(b.pos)), -s_max, s_max))
		if b.has("hk"):   # the second six: a moon disc that hangs and drops, wisps that weave, a small sun that scorches as it passes
			_hk_move(b, delta)
		b.pos += b.vel * delta
		if _plates > 0 and _plate_block(b, delta):
			continue   # ENEMY BRAINS: stopped by a bearer's plate
		var hit := false
		if b.has("ttl"):   # a short-range bolt (the Sun Rifle's fan) fades out
			b.ttl = float(b.ttl) - delta
			if float(b.ttl) <= 0.0:
				continue
				continue
		# the shot's place and size read once, not once a bug (night round 6); read again after any bug that
		# got past the quick test, since a hit can move or resize the shot (ricochet, pierce)
		var bp: Vector2 = b.pos
		var br: float = float(b.r)
		var b_stale := false
		for e in (_NO_BUGS if b.get("ghost", false) else enemies):   # (a "ghost" shot touches nothing itself: the rising moon disc, the sun)
			if b_stale:
				bp = b.pos
				br = float(b.r)
				b_stale = false
			if bp.distance_to(e.pos) >= br + float(e.r) * 0.5:
				continue   # (performance pass: nowhere near it, the commonest answer by far, asked first)
			b_stale = true
			if b.has("hits") and Array(b.hits).has(e.id):
				continue   # a piercing bolt hits each bug once
			if not _can_hurt(e):
				continue   # a boss still arriving: bolts pass through her
			if b.pos.distance_to(e.pos) < float(b.r) + float(e.r) * 0.5:
				var dmg: float = float(b.dmg)
				var ramp_x: float = 1.0   # the build-up on this hit (Sparks and Nyx keep it off the blast: WeaponSteps.BUILD_UP)
				var sigp_cold: bool = float(e.get("slow_t", 0.0)) > 0.0 or float(e.get("freeze_t", 0.0)) > 0.0   # SIGNATURE POWERS: cold BEFORE this hit chills it (Frost)
				if _boss_weak(e):
					dmg *= WEAK_MULT   # her weak point is open (_boss_weak): a reticle shows it
					Sfx.play("weak")
				var emult: float = _drone_mult if b.get("drone", false) else _elem_mult   # the drone has its own element
				dmg *= emult
				dmg = _hk_pre(b, e, dmg)   # the second six: Far Sight, ink, haze, focus, their cards
				if not b.get("drone", false) and not b.has("src"):
					dmg *= _hc_hit(e)   # HERO CHIPS: Steady Aim, Last Line, Boss Breaker
					dmg *= _ks_hero_hit(e)   # the Research Tree: Overwatch, Spotter Drone
				if float(_steps.get("chill_dmg", 0.0)) > 0.0 and (float(e.get("slow_t", 0.0)) > 0.0 or float(e.get("freeze_t", 0.0)) > 0.0):
					dmg *= 1.0 + float(_steps.chill_dmg)   # Frostbite (the rifle's Lv.30): chilled bugs take more
				if float(_steps.get("burn_dmg", 0.0)) > 0.0 and float(e.get("burn_t", 0.0)) > 0.0:
					dmg *= 1.0 + float(_steps.burn_dmg)   # Scorch (Ember's rifle at Lv.30): burning bugs take more
				# WHAT A STREAM DOES, by the hero's element (Shots.STREAM_FX; slow and burn are handled below)
				if String(b.get("shape", "")) == "stream" and not b.get("drone", false):
					var sw: Dictionary = _weapon()
					match _stream_fx:
						"ramp":   # energy: +5% a hit while it stays on one bug
							if time_alive - float(e.get("ramp_at", -9.0)) > 0.6:
								e["ramp"] = 0
							var rmax := int(sw.get("ramp_max", 6)) + int(_steps.get("ramp_max_add", 0))
							dmg *= 1.0 + 0.05 * int(e.get("ramp", 0))
							if bool(sw.get("ramp_pierce", false)) and int(e.get("ramp", 0)) >= rmax:
								b.pierce = true
							e["ramp"] = mini(int(e.get("ramp", 0)) + 1, rmax)
							e["ramp_at"] = time_alive
						"drain":   # void: every hit gives him a little health back
							pilot_hp = minf(pilot_hp + pilot_hp_max * 0.0006 * float(sw.get("drain_x", 1.0)), pilot_hp_max)
							e["drain_at"] = time_alive   # (shown: _draw_elem_signs)
							if float(sw.get("drain_slow", 0.0)) > 0.0:
								e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.0)
								e.slow = maxf(float(e.get("slow", 0.0)), float(sw.drain_slow))
						"mark":   # nightmare: now and then a bolt marks the bug (every bolt crits a marked bug)
							if int(b.get("sn", 0)) % int(sw.get("mark_every", 12)) == 0:
								e.mark_t = maxf(float(e.get("mark_t", 0.0)), float(sw.get("mark_t", 0.4)))
							if float(_steps.get("mark_slow", 0.0)) > 0.0 and float(e.get("mark_t", 0.0)) > 0.0:
								e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.0)
								e.slow = maxf(float(e.get("slow", 0.0)), float(_steps.mark_slow))
				if float(_steps.get("exec", 0.0)) > 0.0 and b.get("charged", false) and float(e.hp) < 0.5 * float(e.hp_max):
					dmg *= 1.0 + float(_steps.exec)   # Execution (Nyx's pistol at Lv.30)
				if float(b.get("heal", 0.0)) > 0.0:   # the void twins' Leech
					if b.get("mend", false) and pilot_hp < pilot_hp_max:   # Mending Volley (bond): the Med Bay pod blinks, and what it gave shows as one gold number
						_mend_acc += pilot_hp_max * float(b.heal)
						if _bond_sign("mending_volley", 4.0):
							_float_text(soldier_pos + Vector2(0, -44), "+%d" % maxi(1, roundi(_mend_acc)), BOND_GOLD)
							_mend_acc = 0.0
					pilot_hp = minf(pilot_hp + pilot_hp_max * float(b.heal), pilot_hp_max)
					e["drain_at"] = time_alive
				if b.has("chip"):
					_chip_hit(b, e)
				# THE ELEMENT ON A WEAPON THAT IS NOT A STREAM (one weapon a hero, ELEM_WPN / HERO_WPN): the energy build-up
				# (Rook s pistol, Orbit s sniper round) and the void drain (Hollow s launcher). The signs on the bug draw from e.ramp / e.drain_at
				if b.has("shape") and not b.get("drone", false) and not b.has("src"):
					var ew: Dictionary = _weapon()
					if float(ew.get("ramp_hit", 0.0)) > 0.0:
						if time_alive - float(e.get("ramp_at", -9.0)) > float(ew.get("ramp_hold", 0.6)):
							e["ramp"] = 0
						ramp_x = 1.0 + float(ew.ramp_hit) * float(int(e.get("ramp", 0)))
						dmg *= ramp_x
						e["ramp"] = mini(int(e.get("ramp", 0)) + 1, int(ew.get("ramp_max", 6)) + int(_steps.get("ramp_max_add", 0)))
						e["ramp_at"] = time_alive
					if float(ew.get("drain_hit", 0.0)) > 0.0 and String(b.get("shape", "")) == "boulder":
						pilot_hp = minf(pilot_hp + pilot_hp_max * float(ew.drain_hit) * float(ew.get("drain_x", 1.0)), pilot_hp_max)
						e["drain_at"] = time_alive
				if float(b.get("marks", 0.0)) > 0.0:   # the nightmare twins' Mark
					e.mark_t = maxf(float(e.get("mark_t", 0.0)), float(b.marks))
					if float(_steps.get("mark_slow", 0.0)) > 0.0:   # Dread (Nyx s Lv.30): a marked bug is slowed
						e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.0)
						e.slow = maxf(float(e.get("slow", 0.0)), float(_steps.mark_slow))
				if float(_steps.get("hit_heal", 0.0)) > 0.0 and b.has("shape"):
					pilot_hp = minf(pilot_hp + pilot_hp_max * float(_steps.hit_heal), pilot_hp_max)   # Hunger (Hollow's twins)
				if _frost_bonus and float(e.get("slow_t", 0.0)) > 0.0:
					dmg *= 1.2
				var shot_chill: float = 0.0   # this shot's own frost slow (Deep Freeze stacks on it)
				if b.get("frost", false):
					if _hq_k == HeroQuests.CODE_SLOW and float(e.get("slow_t", 0.0)) <= 0.0 and not b.get("drone", false):
						_hq_n += 1   # HERO QUESTS: an enemy newly slowed (Frost)
					e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.5)
					shot_chill = minf(maxf(float(FROST_SLOW[clampi(frost_level, 0, 5)]), float(b.get("fslow", 0.0))) + _chill_bonus, 0.6)
					e.slow = maxf(float(e.get("slow", 0.0)), shot_chill)   # never lowers a stronger slow already on it (it used to ASSIGN: a Frost Rounds hit cut a Flak Wall's 50% to 15%)
					if b.get("freeze", false) and not _is_boss(e):   # the Frost Rifle's third shape: Ice lock
						e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 0.9)
				if _hq_k == HeroQuests.CODE_BURN and float(e.get("burn_t", 0.0)) <= 0.0 and (b.get("burn", false) or _burn_level > 0) and e.type != "spore" and not b.get("drone", false):
					_hq_n += 1   # HERO QUESTS: an enemy newly set burning (Ember)
				if b.get("burn", false) and e.type != "spore":   # a fire stream (Shots): a light burn in place of the chill
					# (burn_x, the hotter flame of Ember's shapes, on bugs only since 2026-12-03: a boss keeps 0.4% a second, REVIEW-heroes-balance.md)
					_ignite(e, 1.2, (0.004 if _is_boss(e) else 0.02 * float(b.get("burn_x", 1.0))) * float(e.hp_max))
					if b.get("leap", false):   # Flashover (a fire rifle's third shape): the fire leaps to the nearest other bug
						var near = null
						for o in enemies:
							if o != e and o.type != "spore" and _can_hurt(o) and float(o.get("burn_t", 0.0)) <= 0.0 and Vector2(o.pos).distance_to(e.pos) < 110.0 and (near == null or Vector2(o.pos).distance_to(e.pos) < Vector2(near.pos).distance_to(e.pos)):
								near = o
						if near != null:
							_ignite(near, 2.0, (0.004 if _is_boss(near) else 0.02 * float(b.get("burn_x", 1.0))) * float(near.hp_max))
							_fx_add("impact", near.pos, 30.0, 0.3, rng.randf() * TAU, 1.8, Color(1.0, 0.6, 0.2))
				# hero cards: Deep Freeze slows, Afterburn sets burning
				if _freeze_level > 0:
					e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.5)
					e.slow = maxf(float(e.get("slow", 0.0)), minf(0.12 * _freeze_level, 0.6))   # the higher of this and the shot's own chill (the card reads "at least": round 5 review kept the balance)
					# at full strength a hit can freeze a bug solid for a moment (dev209: ice must SHOW)
					if float(e.slow) >= 0.6 and not _is_boss(e) and rng.randf() < 0.25:
						e.freeze_t = 0.9
				if _burn_level > 0 and e.type != "spore":   # (lit through _ignite since 2026-12-03: it used to REPLACE the fire of the stream it rides on, so the stream's own hotter flame never burned)
					_ignite(e, 1.5 + 0.75 * _burn_level, (0.004 if _is_boss(e) else 0.05 + 0.0125 * (_burn_level - 1)) * float(e.hp_max))   # (a boss 0.4% a second, was 1% until 2026-12-02: with it Ember killed every boss in about half the median time, REVIEW-heroes-balance.md) (a boss burns a fifth as fast, like every other fire: REVIEW-elements.md; levels 2-5 also burn hotter, 5% to 10% a second: REVIEW-heroes-twelve.md)
				if float(e.get("mark_t", 0.0)) > 0.0 and not b.get("lucky", false):   # a Dread Beacon's mark: every bolt crits (dev196)
					dmg *= _crit_dmg
					b.lucky = true
				if _hq_k == HeroQuests.CODE_CRIT and b.get("lucky", false) and not b.get("drone", false) and not b.has("src"):
					_hq_n += 1   # HERO QUESTS: a crit of his (Nyx)
				# a shielded variant's bubble (and a Geode's ward) first: what is counted and shown is what gets through,
				# as everywhere else (_sp_hit, _hk_hurt). The blast and the arcs below use what got through, as before
				# (whether a bubble should shield its neighbours is a balance question; sweep 2026-12-02: a "10" floated over an unhurt bubble)
				dmg = _sigp_hit(b, e, dmg, sigp_cold)   # SIGNATURE POWERS: Frost's brittle cold, Nyx's crits, Orbit's moon round
				dmg = _through_shield(e, dmg)
				stat_pilot_dmg += minf(dmg, maxf(e.hp, 0.0))
				_hevo_count(b, dmg, e)   # the hero s row, the drone s, or the evolution that fired it
				_show_dmg(e, dmg, bool(b.get("lucky", false)), emult)
				# HOW IT LANDS (Shots.FEEL): a pellet a small sharp spark, a snowball a wide soft puff,
				# the stream a light spatter (not on every bolt), the cannon a blast in his element
				var hsh := String(b.get("shape", ""))
				var hfeel: Dictionary = Shots.feel(hsh)
				var hcol: Color = Color(0.7, 0.92, 1.0) if b.get("frost", false) else Color.WHITE
				if hsh != "":
					hcol = Color(Shots.colours(_shot_key)[1]).lerp(Color.WHITE, 0.45)
				if hsh == "" or int(b.get("sn", 0)) % int(hfeel.hit_every) == 0:
					var hpic := _shot_fx("hit") if hsh != "" else ""   # Luna's frost splash when it is painted
					var hsize: float = (float(hfeel.hit) if hsh != "" else 26.0) * (1.35 if b.get("big", false) and hsh == "pellet" else 1.0)
					_fx_add(hpic if hpic != "" else "impact", b.pos, hsize * (1.5 if hpic != "" else 1.0), 0.24, rng.randf() * TAU, 1.6, Color.WHITE if hpic != "" else hcol)
					_mx.spark(b.pos, hcol, hsize * 1.3)   # Luna s three-frame flash (pooled)
					if hsh != "":
						_shot_bits(b.pos, 3 if hsh == "ball" else 1, 90.0)
					if hsh == "ball":   # the snowball bursts: a second, slower puff around the first
						_fx_add("impact", b.pos, 22.0, 0.34, rng.randf() * TAU, 2.3, Color(hcol, 0.55))
				_brains_hit(e, dmg)   # ENEMY BRAINS: a sidestepper leans and dashes out of his column
				e.hp -= dmg
				_sigp_finish(b, e)   # SIGNATURE POWERS: Nyx's finishing blow (its own kill: the hit's dmg below stays the hit's)
				if not b.get("drone", false) and not b.has("src"):
					_ks_after_hit(b, e, dmg)   # the Research Tree: Crit Arc, Wingman Link
				e.hit_t = HIT_FLINCH_T
				if _hq_k >= HeroQuests.CODE_STRAY and not b.get("drone", false) and not b.has("src"):
					_hq_hit(b, e, dmg)   # HERO QUESTS: stray bolts, far / close / wisp kills
				_hevo_hit(b, e)
				_hk_post(b, e, dmg)   # the second six: coins, icicle rings, puddles, ghost-flame, seekers
				if b.get("shrap", false):
					e["by_shrap"] = true
				if (_shove or (_bonds.has("bastion_rounds") and (bool(b.get("pierce", false)) or bool(b.get("rail", false)) or int(b.get("pierce_left", 0)) > 0))) and not _is_boss(e) and not b.get("drone", false) and not b.get("shrap", false):   # Heavy Caliber / Bastion Rounds: the hit shoves it back up
					e.pos = Vector2(e.pos) + Vector2(0.0, -10.0)
					if not _shove and _bond_sign("bastion_rounds", 0.35):   # Bastion Rounds (bond): a gold knock on the bug, the Plating pod blinks
						_fx_add("impact", Vector2(e.pos) + Vector2(0.0, float(e.r) * 0.6), 26.0, 0.18, -PI / 2.0, 1.6, BOND_GOLD)
				if float(_steps.get("kill_heal", 0.0)) > 0.0 and String(b.get("shape", "")) == "stream" and float(e.hp) <= 0.0:
					pilot_hp = minf(pilot_hp + pilot_hp_max * float(_steps.kill_heal), pilot_hp_max)   # Devour (Hollow's rifle)
				if int(_steps.get("shatter", 0)) > 0 and b.get("charged", false) and float(e.hp) <= 0.0:   # Shatter (the pistol's Lv.30)
					for si in int(_steps.shatter):
						var sb: Dictionary = b.duplicate(true)
						sb.pos = Vector2(e.pos)
						sb.vel = Vector2.RIGHT.rotated(TAU * si / float(_steps.shatter) + 0.3) * 420.0
						sb.dmg = float(b.dmg) * 0.2
						sb.charged = false
						sb.big = false
						sb.pierce = false
						sb.tid = -2
						sb.hits = [e.id]
						sb.ttl = 0.4
						_shard_q.append(sb)
				Sfx.play("boss_hit" if _is_boss(e) else (String(hfeel.hit_snd) if hsh != "" else "hit"), rng.randf_range(0.92, 1.08))
				if not b.get("drone", false): Sfx.play("el_" + _bolt_set)   # a small accent in the hero s element (at most seven a second)
				shake = maxf(shake, float(hfeel.hit_shake) if hsh != "" else 0.0)
				if float(b.get("splash", 0.0)) > 0.0:
					var own_bu: bool = WeaponSteps.BUILD_UP.has(_shot_key)   # Sparks / Nyx: their build-up is for the ONE bug hit, not the bugs around it
					var sdmg: float = (dmg / ramp_x) if own_bu else dmg
					var hq_blast: bool = _hq_k == HeroQuests.CODE_BLAST and not b.get("drone", false) and not b.has("src")
					if hq_blast:
						_hq_n += 1   # HERO QUESTS: the enemy his blast hit, and below each one it caught (Hollow)
					for o in enemies:
						if o != e and o.pos.distance_to(b.pos) < float(b.splash):
							if _can_hurt(o):
								if hq_blast:
									_hq_n += 1
								_hevo_count(b, sdmg * float(b.get("splash_share", 0.6)), o)   # the blast counts too (the damage list)
								if b.has("sigx"):   # SIGNATURE POWERS: Orbit's harder round, its blast too (under the signature's row)
									_lift(_sig_id, minf(sdmg * float(b.get("splash_share", 0.6)), maxf(float(o.hp), 0.0)) * (1.0 - 1.0 / float(b.sigx)))
							o.hp -= (sdmg * float(b.get("splash_share", 0.6))) if _can_hurt(o) else 0.0
							if _can_hurt(o):
								o.hit_t = HIT_FLINCH_T   # the bugs caught in the blast flinch too
								if float(_weapon().get("drain_hit", 0.0)) > 0.0:   # Hollow s blast drains every bug it catches (a quarter of the shell s own drain each)
									pilot_hp = minf(pilot_hp + pilot_hp_max * float(_weapon().drain_hit) * 0.25, pilot_hp_max)
									o["drain_at"] = time_alive
								if not own_bu and float(_weapon().get("ramp_hit", 0.0)) > 0.0 and float(b.get("splash", 0.0)) > 0.0:   # Orbit s focus: a bug the round s shock caught is in his sights (his next round on it hits harder)
									if time_alive - float(o.get("ramp_at", -9.0)) > float(_weapon().get("ramp_hold", 0.6)):
										o["ramp"] = 0
									o["ramp"] = mini(int(o.get("ramp", 0)) + 2, int(_weapon().get("ramp_max", 6)))
									o["ramp_at"] = time_alive
								if hsh == "boulder" and _bolt_set == "void" and not _is_boss(o):   # the black orb pulls them in
									o.pos = Vector2(o.pos) + (Vector2(b.pos) - Vector2(o.pos)).limit_length(16.0 * (1.0 + float(_steps.get("pull_x", 0.0))))
								if float(_steps.get("blast_mark", 0.0)) > 0.0:   # Terror (Nyx's cannon)
									o.mark_t = maxf(float(o.get("mark_t", 0.0)), float(_steps.blast_mark))
								if float(b.get("splash_slow", 0.0)) > 0.0:   # the twins' Packed shots
									o.slow_t = maxf(float(o.get("slow_t", 0.0)), 1.5)
									o.slow = maxf(float(o.get("slow", 0.0)), float(b.splash_slow))
					var bpic := _shot_fx("burst") if hsh == "boulder" else ""   # Luna's shattering burst
					if bpic != "":
						_fx_add(bpic, b.pos, float(b.splash) * 1.5, 0.42, rng.randf() * TAU, 1.75, Color.WHITE)
						_shot_bits(b.pos, 7, 200.0)
					else:
						_fx_add("nova", b.pos, float(b.splash) * 0.75, 0.34, 0.0, 1.8, Color(hcol, 0.95) if hsh != "" else Color(0.8, 0.5, 1.0))
					if hsh == "boulder":
						if float(_steps.get("patch", 0.0)) > 0.0:   # Ice field (the cannon's Lv.30)
							_ice_patches.append({"pos": Vector2(b.pos), "r": float(b.splash) * 0.95, "t": float(_steps.patch), "max": float(_steps.patch), "burn": int(_steps.get("patch_burn", 0)) > 0})
							while _ice_patches.size() > 3:   # never more than three on the field: the oldest goes
								_ice_patches.pop_front()
						Sfx.play("boom", rng.randf_range(0.94, 1.06))
						hitstop = maxf(hitstop, 0.03)
				if int(b.get("weld", 0)) > 0:   # Arc Weld (Sparks card)
					_chain(e, int(b.weld), dmg * 0.6)
				if int(b.get("spark", 0)) > 0:
					if _hq_k == HeroQuests.CODE_ARC and not b.get("drone", false):
						_hq_n += 1   # HERO QUESTS: a bolt of his that arcs on (Sparks)
					_chain(e, int(b.spark), dmg * (0.5 + (float(_steps.get("arc_dmg", 0.0)) if b.get("arc", false) else 0.0)) * _chain_mult)
				# Void set bonus: every 5th bolt flies on through
				hit = not b.get("pierce", false)
				if b.has("pass_splash"):   # Gizmo s gear: it rolled through this bug, the burst waits for the next
					hit = false
					b.splash = float(b.pass_splash)
					b.erase("pass_splash")
				# Piercing Rounds: passes through this bug if it still has passes left
				if hit and int(b.get("pierce_left", 0)) > 0:
					b.pierce_left = int(b.pierce_left) - 1
					hit = false
					if _phase_bonus:   # Phase Bolts overcharged (Hollow)
						b.dmg = float(b.dmg) * 1.3
					if _pierce_bonus:
						b.dmg = float(b.dmg) * 1.25
				# Ricochet (card): the shot that stops here bounces on to the nearest bug it has not hit
				if hit and int(b.get("rico", 0)) > 0:
					var r_c: Array = []   # the bugs in reach it has not hit, nearest first
					for o in enemies:
						if o != e and float(o.hp) > 0.0 and _can_hurt(o) and not b.hits.has(o.id) and Vector2(o.pos).distance_to(e.pos) < 190.0:
							r_c.append(o)
					r_c.sort_custom(func(x, y): return Vector2(x.pos).distance_to(e.pos) < Vector2(y.pos).distance_to(e.pos))
					# Prism Shot (evolution): the first bounce splits to TWO bugs at a quarter strength each (was half); a split bounces on once at most
					var r_n: int = mini(r_c.size(), 2 if _prism and not b.get("split", false) else 1)
					if r_n == 0 and _prism and _is_boss(e) and float(e.hp) > 0.0 and not b.get("split", false):   # Prism Shot against a boss alone: the shot splits inside it
						_hevo_hurt(e, float(b.dmg) * _rico_keep * BOSS_PRISM * _evo_k("prism_shot"), "prism_shot")
						zaps.append({"a": Vector2(b.pos), "b": Vector2(e.pos) + Vector2(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.5, 0.2)) * float(e.r), "life": 0.1, "seed": rng.randf() * 100.0})
					for r_i in r_n:
						var r_best = r_c[r_i]
						var rb: Dictionary = b.duplicate(true)
						rb.rico = int(b.rico) - 1
						rb.dmg = float(b.dmg) * float(b.get("rico_keep", _rico_keep))
						rb.pos = Vector2(e.pos)
						rb.vel = (Vector2(r_best.pos) - Vector2(e.pos)).normalized() * maxf(Vector2(b.vel).length(), 520.0)
						rb.tid = int(r_best.id)
						rb.hits.append(e.id)
						rb["ttl"] = 0.6
						rb["lane"] = 60 + int(b.rico)
						rb["split"] = true
						if _prism:   # (the damage list: with Prism Shot the bounces go under its name)
							rb["evo"] = "prism_shot"
						if r_n > 1:   # each split carries a quarter and has one bounce left at most
							rb.dmg = float(rb.dmg) * 0.25 * _evo_k("prism_shot")
							rb.rico = mini(int(rb.rico), 1)
						rb.erase("seek")
						if String(rb.get("shape", "")) == "stream":   # a bounce is a single bolt, not part of the ribbon
							rb.shape = "pellet"
						bounced.append(rb)
						zaps.append({"a": Vector2(e.pos), "b": Vector2(r_best.pos), "life": 0.1, "seed": rng.randf() * 100.0})
				if not hit:
					b.hits.append(e.id)
				stat_hits += 1
				for k in 3:
					sparks.append({"pos": b.pos, "vel": Vector2(rng.randf_range(-100, 100), rng.randf_range(-100, 100)), "life": 0.3, "col": Color(0.2, 0.85, 1.0)})
				break
		if not hit and b.pos.y > -30.0 and b.pos.y < FIELD_H + 30.0 and b.pos.x > -30.0 and b.pos.x < FIELD_W + 30.0:
			live.append(b)
	live.append_array(bounced)
	live.append_array(_shard_q)
	_shard_q.clear()
	bullets = live
	var live_eb: Array = []
	for b in enemy_bullets:
		var msl: bool = String(b.get("kind", "")) == "msl"
		if msl and not _msl_step(b, delta):
			continue   # HOMING MISSILES: out of fuel, it has tumbled and popped (harmless)
		b.pos += b.vel * delta
		var shot_down := false
		var hittable: bool = not b.get("boss", false) and not (msl and float(b.fuel) <= 0.0)   # (a tumbling missile is spent: nothing to shoot)
		for pb in bullets:
			if hittable and pb.pos.distance_to(b.pos) < 14.0:   # a boss's shots cannot be shot down: move
				shot_down = true
				# Mirror Shell (talent card): the shot is thrown back up the way it came, as a bolt of
				# ours; overcharged, our bolt flies on instead of being spent
				if _mirror > 0 and not pb.has("src") and not pb.get("mirrored", false):
					var back: Vector2 = -Vector2(b.vel).normalized() * 420.0
					bullets.append({"pos": b.pos, "vel": back, "dmg": float(pb.dmg) * float(MIRROR_BACK[clampi(_mirror - 1, 0, 4)]), "r": 10.0, "tid": -1,
						"col": "cyan", "big": false, "pierce": false, "hits": [], "mirrored": true})
					_fx_add("spark", b.pos, 30.0, 0.25, 0.0, 1.6, Color(0.7, 0.95, 1.0))
				if not _mirror_through:
					pb.pos = Vector2(-999, -999)
				break
		if shot_down:
			_burst_gone(b)   # ENEMY STYLES: one rivet of a burst shot down = the whole burst, as one rivet was before
			_burst(b.pos, 5.0, Color(1.0, 0.6, 0.9), 4)
			score += 10
			if msl:
				_msl_down(b)   # HOMING MISSILES: it pays like a small kill
			continue
		if String(b.get("kind", "")) == "lob":   # ENEMY STYLES: a Spitter's lob is harmless in the air and lands on its shadow
			if _lob_step(b, delta):
				live_eb.append(b)
			continue
		var at_him: bool = (b.get("boss", false) and not b.get("base", false)) or msl   # a boss shot aimed at the HERO (only a volley she aimed at the base hurts it); a missile chases him to the dome
		if Backdrop.inside_field(Vector2(FIELD_W / 2, BASE_Y), DOME_RX, DOME_RY, b.pos) and (not at_him or b.pos.y > soldier_pos.y + 16.0):   # (a hero sitting low on the dome is still in its way)
			if not b.get("nobase", false) and not at_him:   # a shot aimed at the hero (the Wrecker's rivets, a boss's fan, even once she is dead) dies on the field harmlessly
				if shield > 0.0 and _pulse_live <= 0.0:
					_mx.ripple(b.pos, MotionFx.shield_col(elite, _theme_col))   # a ring where it lands
				_hurt_base(float(b.get("bdmg", 8.0)))   # (ENEMY STYLES: a burst's rivets a third each)
			_burst(b.pos, 6.0, Color(0.18, 0.9, 1.0), 4)
			continue
		if String(b.get("kind", "")) == "poison" and b.pos.distance_to(soldier_pos) < 18.0:
			# the Hive Mother's poison: a lighter hit, then it eats at him for a few seconds (only when the hit lands:
			# the Guard drone or a Decoy dodge used to stop the hit and still let the poison on, sweep 2026-12-02)
			if _hurt_pilot(GOO_DMG * 0.5):
				stat_hit_bullet += 1
				_poison_t = POISON_T
				_float_text(soldier_pos + Vector2(0, -52), "POISONED", Color(0.55, 1.0, 0.4), true)
			_burst(b.pos, 14.0, Color(0.5, 1.0, 0.35), 10)
			continue
		if _eb_hit(b):
			if b.has("bid"):   # ENEMY STYLES: a burst lands at most once, and no more often than one rivet did
				if _burst_spent(int(b.bid)):
					continue   # a rivet of a burst that has already reached him does nothing
				_burst_spend(int(b.bid))   # (spent now, whether this rivet hurts him or is evaded or blocked)
			if inv_t <= 0.0:
				stat_hit_bullet += 1
			_hurt_pilot(float(b.get("dmg", GOO_DMG)))
			continue
		if b.pos.y < FIELD_H + 20.0 and b.pos.y > -80.0 and b.pos.x > -80.0 and b.pos.x < FIELD_W + 80.0:   # (off the top or a side it is gone too: a boss spiral threw half its shots up and they flew on for the whole run)
			live_eb.append(b)
	enemy_bullets = live_eb

func _update_enemies(delta: float) -> void:
	_update_poison(delta)
	_spots_step(delta)   # SPOTTERS: the circles close and land
	_escort_tick(delta)   # BOSS ESCORTS: a group due?
	var live: Array = []
	var centre := Vector2(FIELD_W / 2, BASE_Y)
	_update_auras(delta)   # support variants (boosters, healers)
	for e in enemies:
		var def: Dictionary = StageData.ENEMIES[e.type]
		e.t += delta
		if float(e.get("hit_t", 0.0)) > 0.0:
			e.hit_t = float(e.hit_t) - delta   # the flinch after a hit (_draw_enemy)
		var prev: Vector2 = e.pos
		if e.state == "hatch":
			e.pos += e.vel * delta
			e.vel.y += 90.0 * delta
			if e.t > 0.7:
				e.state = "fly"
		match ("sp" if e.has("sp") else ("dummy" if e.has("dummy") else ("runner" if e.has("runner") else ("flank" if e.has("flank") else ("escort" if e.has("esc") else ("form" if float(e.get("form_t", 0.0)) > 0.0 else String(def.move))))))):
			"sp":   # SET-PIECES: a Scout of the swarm ring, a meteor, a Gunner of the firing line
				_sp_move(e, delta)
			"escort":   # BOSS ESCORTS: a hunter after its flank curve (the block after _boss_move)
				_escort_step(e, delta)
			"flank":   # ENEMY BRAINS: in from an upper side on a curve
				_flank_step(e, delta)
			"form":   # in formation: straight down at the formation's pace, so the shape holds
				e.pos.y += maxf(float(e.get("form_speed", e.speed)), FORM_SPEED * _bug_speed) * delta   # its own pace (one kind = one pace), never a crawl
				e.form_t = float(e.form_t) - delta
				if STYLES and _fam(e) == 0:   # ENEMY STYLES: a Hive shape is held loosely, each bug bobbing in its place
					e.pos.x += cos(float(e.t) * 3.4 + float(e.ph)) * HIVE_BOB * delta
			"clutch":   # ENEMY STYLES: a Hive Mother's clutch sinks and hatches
				_clutch_step(e, delta)
			"dummy":   # a target on the Try window s range: it drops into its place and sways there
				e.pos = Vector2(e.pos).lerp(Vector2(e.home) + Vector2(sin(e.t * 1.3 + float(e.ph)) * 7.0, cos(e.t * 0.9 + float(e.ph)) * 4.0), minf(delta * 7.0, 1.0))
			"crate":
				# a supply drop: drifts down, hangs and sways, then lifts away if nobody opens it
				if e.t > SUPPLY_STAY:
					e.pos.y -= 160.0 * delta
					if e.pos.y < -30.0:
						e.gone = true
				elif e.pos.y < FIELD_H * 0.3:
					e.pos.y += 70.0 * delta
				else:
					e.pos.x += sin(e.t * 1.2 + e.ph) * 22.0 * delta
			"runner":
				e.pos.y += e.speed * delta   # straight down its lane for the base
			"straight":
				if e.state == "hatch":
					pass
				else:
					e.pos.y += e.speed * delta
				e.pos.x += sin(e.t * 1.6 + e.ph) * 8.0 * delta
			"blink":
				# a Spark Mote (Rudy 2026-11-26: a charged particle, not an insect): it hangs still for a
				# beat, then snaps a short hop sideways and down, leaving a streak of lightning. A hop
				# covers what it would have flown in the wait, so its pace down the screen is its speed.
				if e.state != "hatch" and not hive_brains:
					e.pos.y += e.speed * delta
				elif e.state != "hatch":
					if not e.has("blink_t"):
						e.blink_len = rng.randf_range(0.35, 0.6)
						e.blink_t = float(e.blink_len) * rng.randf()
					e.blink_t = float(e.blink_t) - delta
					if e.blink_t <= 0.0:
						var bside: float = -1.0 if rng.randf() < 0.5 else 1.0
						if e.pos.x < 70.0: bside = 1.0
						elif e.pos.x > FIELD_W - 70.0: bside = -1.0
						var bfrom: Vector2 = e.pos
						e.pos += Vector2(bside * rng.randf_range(30.0, 50.0), float(e.speed) * float(e.blink_len))
						e.pos.x = clampf(e.pos.x, 20.0, FIELD_W - 20.0)
						if bfrom.y > 0.0 and _blinks.size() < 40:
							_blinks.append({"a": bfrom, "b": Vector2(e.pos), "life": BLINK_T, "seed": rng.randf() * 100.0})
						prev = e.pos   # a hop is not speed: no lean, no stretch
						e.blink_len = rng.randf_range(0.35, 0.6)
						e.blink_t = float(e.blink_len)
			"flit":
				# Scouts dart sideways in quick bursts, then drift, like flies
				if e.state != "hatch" and hive_brains and _way_of(def) == "drone":   # ENEMY STYLES: a Mite flies straight legs with hard stops
					_drone_step(e, delta)
				elif e.state != "hatch" and not hive_brains:
					e.pos.y += e.speed * delta
				elif e.state != "hatch":
					e.dart_t = float(e.get("dart_t", 0.5)) - delta
					if e.dart_t <= 0.0:
						e.dart_t = rng.randf_range(0.6, 1.4)
						var side: float = -1.0 if rng.randf() < 0.5 else 1.0
						if e.pos.x < 60.0: side = 1.0
						elif e.pos.x > FIELD_W - 60.0: side = -1.0
						e.dart_vx = side * rng.randf_range(90.0, 150.0) * StageData.speed_mult(stage)
					e.dart_vx = float(e.get("dart_vx", 0.0)) * exp(-4.0 * delta)
					e.pos.x = clampf(e.pos.x + e.dart_vx * delta, 20.0, FIELD_W - 20.0)
					# a dart steals a little from the descent, the pause gives it back
					e.pos.y += e.speed * (1.15 - 0.4 * clampf(absf(e.dart_vx) / 150.0, 0.0, 1.0)) * delta
			"scurve":
				e.pos.y += e.speed * delta
				if _way_of(def) != "conveyor":   # (ENEMY STYLES: a Hulk comes straight down at an even pace, like a conveyor; it stops only to Rebuild)
					e.pos.x += cos(e.t * 1.4 + e.ph) * 80.0 * delta
			"hover":
				_spitter_dodge(e, delta)
				# descend to a third of the screen, then drift sideways and spit at the pilot
				var hover_y := FIELD_H * 0.3 + sin(e.ph) * 40.0
				var burst: bool = _fire_style(def) == "burst"   # ENEMY STYLES: the Rivet Gun slides on a rail and fires bursts
				if e.pos.y < hover_y and e.t < 9.0:
					e.pos.y += e.speed * delta
				elif e.t < 9.0:
					if burst:
						_rail_step(e, delta)
					else:
						e.pos.x += sin(e.t * 0.9 + e.ph) * 50.0 * delta
						e.pos.y += 8.0 * delta
				else:
					e.pos.y += e.speed * 1.3 * delta   # done hovering: comes down for the base
				var sliding: bool = burst and ((e.has("rail_to") and e.t < 9.0) or e.has("bu_left"))   # (it fires only once it has stopped)
				if burst and e.has("bu_left"):
					_burst_step(e, delta)
				if e.fire_t > SPIT_WARN and e.fire_t - delta <= SPIT_WARN and e.pos.y > 40.0 and not sliding:
					Sfx.play("spit")   # the telegraph starts (drawn in _draw_enemy)
				if float(e.get("freeze_t", 0.0)) <= 0.0 and not _hk_blind(e):   # frozen bugs hold their fire; so do bugs in an Ink Cloud or coated in blinding ink
					e.fire_t -= delta
					if sliding:
						e.fire_t = maxf(float(e.fire_t), SPIT_WARN + 0.05)   # its pod fills on the way, the last of it once it has stopped
				if e.fire_t <= 0.0 and e.pos.y > 40.0 and float(e.get("freeze_t", 0.0)) <= 0.0 and not _hk_blind(e):   # (a booster's aura kept counting down a frozen or blinded spitter: it fired anyway)
					e.fire_t = float(def.fire_every) * _spit_mult
					e.shots = int(e.get("shots", 0)) + 1
					# every other shot goes for the base instead of the pilot
					# a goo glob leaves the mouth of the sac on the art; a Rivet Gun fires a faster rivet
					var mouth := _muzzle_of(e, float(def.size) * 1.35, float(e.get("tilt_s", 0.0)))
					var shot: String = String(def.get("shot", "goo"))
					var shot_v: float = 200.0 if shot == "rivet" else (230.0 if shot == "laser" else (185.0 if shot == "arc" else (170.0 if shot == "shard" else (150.0 if shot == "lava" else 135.0))))
					var aim_at: Vector2 = _brain_aim(e, mouth, shot_v) if e.shots % 3 != 0 else Vector2(e.pos.x + rng.randf_range(-60, 60), BASE_Y - 40.0)   # (ENEMY BRAINS: a smart one leads him)
					if e.has("aim_lead") and e.shots % 3 != 0:
						_ways_count("b_aimed")
					var dir: Vector2 = (aim_at - mouth).normalized()
					var sp: int = _spot_try(e, mouth) if e.shots % 3 != 0 else 0   # SPOTTERS / MISSILES: 1 = a circle or a missile in place of its shot at him, 2 = it holds fire (a boss mark is up)
					if sp == 2:
						e.fire_t = SPOT_HOLD
						e.shots = int(e.shots) - 1
					elif sp == 1:
						pass
					elif shot == "goo" and _fire_style(def) == "lob":   # ENEMY STYLES: the Hive Spitter lobs its goo onto where he was (or onto the dome)
						var land: Vector2 = aim_at if e.shots % 3 != 0 else _lob_dome_spot(aim_at.x)
						_lob(mouth, land, e.shots % 3 == 0)
						if stage >= 25 and rng.randf() < 0.3:   # two globs, side by side
							_lob(mouth, Vector2(clampf(land.x + (44.0 if rng.randf() < 0.5 else -44.0), 20.0, FIELD_W - 20.0), land.y), e.shots % 3 == 0)
					elif burst:   # ENEMY STYLES: three rivets on one line (a burst lands at most once; every third on the dome)
						_burst_start(e, mouth, dir, shot_v, e.shots % 3 == 0)
					else:
						enemy_bullets.append({"pos": mouth + dir * 4.0, "vel": dir * shot_v, "kind": shot, "ph": rng.randf() * TAU})
						# from stage 25 a Spitter sometimes spits two globs in a small V
						if stage >= 25 and rng.randf() < 0.3:
							var d2 := dir.rotated(0.22 if rng.randf() < 0.5 else -0.22)
							enemy_bullets.append({"pos": mouth + d2 * 4.0, "vel": d2 * shot_v, "kind": shot, "ph": rng.randf() * TAU})
					for k in (4 if sp != 2 else 0):
						sparks.append({"pos": mouth, "vel": dir.rotated(rng.randf_range(-0.8, 0.8)) * rng.randf_range(30, 80), "life": 0.3, "col": Color(0.75, 0.4, 1.0)})
			"dive":
				# Kamikaze on the base (Rudy): flies in, stops to lock on (wings fold, a red line
				# shows where it will hit), then dives at the dome about twice as fast as other
				# bugs. It ignores the pilot. Shoot it during the dive or it hits the shield hard.
				if e.state == "fly" and _rush_of(e) == "missile":   # ENEMY STYLES: the Scrap Dart sets off on its curve at once (no lock, no red line)
					_mis_wave(e, def)
				elif e.state == "fly":
					e.pos.y += e.speed * 1.3 * delta
					e.pos.x += sin(e.t * 1.2 + e.ph) * 30.0 * delta
					if e.pos.y > FIELD_H * float(e.get("lock_y", 0.24)):
						e.state = "aim"
						e.t_state = 0.0
						e.target = Vector2(clampf(e.pos.x + rng.randf_range(-110.0, 110.0), FIELD_W * 0.18, FIELD_W * 0.82), BASE_Y - DOME_RY * 0.85)
						if _rush_of(e) == "darts":   # ENEMY STYLES: the Hive Stinger stops and darts three times instead (no lock, no red line)
							_sting_start(e)
				elif e.state == "aim":
					e.t_state += delta
					e.pos.y += 6.0 * delta   # hangs in the air while it locks on
					if e.t_state > 0.6:
						e.state = "dive"
						# own field: e.vel is re-measured from movement every frame below
						e.dive_v = (Vector2(e.target) - e.pos).normalized() * e.speed * float(def.dive_mult)
				elif e.state == "stop":   # ENEMY STYLES: a Stinger's hover-twitch stop, then its next dart at today's dive speed
					if _sting_twitch(e, delta):
						_sting_go(e, float(e.speed) * float(def.dive_mult), false)
				elif e.has("mis"):   # ENEMY STYLES: a Dart on its curve (then straight on along its last line, into the dome)
					_mis_step(e, delta)
				else:
					if not _sting_leg_done(e):   # (a Stinger at the end of a dart stops again)
						e.pos += Vector2(e.dive_v) * delta
			"wrecker":
				# the Wrecker (Scrap Belt mini-boss): drops to hover height, slides over a turret
				# and lowers its claw arm onto it: the turret is HELD (it cannot fire) until the
				# Wrecker has taken a quarter of its health since the grab, then it lets go, lifts
				# and goes for another one a few seconds later. With no turret it hangs over the base.
				var hover_y := 150.0
				if not e.get("arrived", false):
					e.pos.y += e.speed * delta
					if e.pos.y >= hover_y:
						e.arrived = true
						Sfx.play("boss")
						e.state = "seek"
						e.grab_cd = 1.5
				else:
					var held: Dictionary = {}
					for t in _pods:
						if int(t.get("held_by", -1)) == int(e.id):
							held = t
					match String(e.state):
						"seek":
							e.grab_cd = float(e.get("grab_cd", 0.0)) - delta
							# (Rudy 2026-12-02: "it does the same thing over and over: comes down in the same place, never
							# moves left or right"). Between grabs it now SWEEPS the sky side to side and throws fans of
							# three rivets at the hero; then it goes for a DIFFERENT pod than last time.
							var target: Dictionary = {}
							var bd := 1e9
							var last_m: int = int(e.get("last_mount", -99))
							for t in _pods:
								if t.drop >= 1.0 and not _pod_held(int(t.mount)):   # (a pod held by a Wrecker that died is free again)
									var dx: float = absf(t.pos.x - e.pos.x) + (9999.0 if int(t.mount) == last_m and _pods.size() > 1 else 0.0)
									if dx < bd:
										bd = dx
										target = t
							var sweeping: bool = e.grab_cd > 0.0 or target.is_empty()
							var want_x: float = FIELD_W * 0.5 + sin(e.t * 0.85 + float(e.get("ph", 0.0))) * FIELD_W * 0.34 if sweeping else float(target.pos.x)
							e.pos.x = lerpf(e.pos.x, want_x, delta * (1.6 if sweeping else 1.2))
							e.pos.y = lerpf(e.pos.y, hover_y + (sin(e.t * 1.7) * 26.0 if sweeping else 0.0), delta * 2.0)
							if sweeping:
								e.fan_t = float(e.get("fan_t", 1.2)) - delta
								if e.fan_t <= 0.0 and pilot_hp > 0.0:
									e.fan_t = 2.2
									var mouth: Vector2 = e.pos + Vector2(0.0, 44.0)
									var aim: Vector2 = (soldier_pos - mouth).normalized()
									for k in 3:
										var dk: Vector2 = aim.rotated(0.26 * float(k - 1))
										enemy_bullets.append({"pos": mouth + dk * 6.0, "vel": dk * 190.0, "kind": "rivet", "ph": rng.randf() * TAU, "nobase": true})   # aimed at the hero: a miss fizzles on the force field (still shootable)
									_burst(mouth, 14.0, Color(1.0, 0.7, 0.35), 8)
							e.ext = move_toward(float(e.get("ext", 0.0)), 0.0, delta * 2.0)
							if not target.is_empty() and e.grab_cd <= 0.0 and absf(e.pos.x - float(target.pos.x)) < 12.0:
								e.state = "drop"
								e.target_mount = int(target.mount)
						"drop":
							var ty: float = BASE_Y - 178.0
							e.pos.y = move_toward(e.pos.y, ty, delta * 130.0)
							e.ext = move_toward(float(e.get("ext", 0.0)), 1.0, delta * 1.6)
							if e.pos.y >= ty - 1.0 and float(e.ext) >= 1.0:
								for t in _pods:
									if int(t.mount) == int(e.target_mount):
										t.held_by = int(e.id)
								e.last_mount = int(e.target_mount)
								e.state = "hold"
								e.grab_hp = e.hp
								shake = maxf(shake, 0.4)
								Sfx.play("hull")
								_float_text(e.pos + Vector2(0, -70), "POD GRABBED!", Color(1.0, 0.5, 0.4), true)
						"hold":
							if not held.is_empty():   # it tears at the pod: the shield drains until it is shot off
								shield = maxf(shield - shield_max * 0.02 * delta, 0.0)
							e.pos.x += sin(e.t * 2.0) * 6.0 * delta
							e.hold_t = float(e.get("hold_t", 0.0)) + delta
							# shot off (a quarter of its health since the grab) or it tires after HOLD_MAX s
							# (Elite 15 fell to this: an Elite Wrecker took too long to shoot off)
							if e.hp < float(e.get("grab_hp", e.hp)) - e.hp_max * 0.25 or float(e.hold_t) >= WRECKER_HOLD_MAX:
								if not held.is_empty():
									held.held_by = -1
								e.state = "lift"
								e.hold_t = 0.0
								e.grab_cd = float(def.grab_every)
								_burst(e.pos + Vector2(0, 60), 24.0, Color(0.3, 0.9, 1.0), 14)
								pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
						"lift":
							e.ext = move_toward(float(e.get("ext", 0.0)), 0.0, delta * 2.5)
							e.pos.y = move_toward(e.pos.y, hover_y, delta * 110.0)
							if e.pos.y <= hover_y + 1.0:
								e.state = "seek"
			"spore":
				# a Drifter's spore pod: pops out, then sinks slowly toward the base, swaying
				e.vel.y = move_toward(float(e.vel.y), e.speed, 120.0 * delta)
				e.vel.x = float(e.vel.x) * exp(-2.0 * delta)
				e.pos += e.vel * delta + Vector2(sin(e.t * 2.3 + e.ph) * 14.0 * delta, 0.0)
			"boss":
				_boss_move(e, def, delta, live)   # the whole boss move lives in the BOSS ENTRANCE AND DEFEAT block now
		_brains_move(e, prev, delta)   # ENEMY BRAINS: a sidestep's lean and dash, a scattered pack's daze
		_ways_move(e, prev, delta)   # FAMILY WAYS: a charging Nimbus holds still, a Junk Bolt is pulled to a machine
		# frozen solid: it does not move (or shoot) until the ice breaks
		if float(e.get("freeze_t", 0.0)) > 0.0:
			e.freeze_t = float(e.freeze_t) - delta
			e.pos = prev
			if float(e.freeze_t) <= 0.0:
				_burst(e.pos, float(e.r) * 0.6, Color(0.75, 0.92, 1.0), 6)   # the ice breaks
		# Frost Rounds: a slowed bug covers only part of its move
		if float(e.get("slow_t", 0.0)) > 0.0:
			e.slow_t = float(e.slow_t) - delta
			if float(e.slow_t) <= 0.0:
				e.slow = 0.0   # the slow wears off with its timer (a later small slow used to bring back the biggest one it ever had)
			e.pos = prev.lerp(e.pos, 1.0 - float(e.get("slow", 0.0)))
		if float(e.get("mark_t", 0.0)) > 0.0:   # a Dread Beacon's mark wears off
			e.mark_t = float(e.mark_t) - delta
		# a booster's aura: the bug covers 30% more ground this frame
		if float(e.get("boost_t", 0.0)) > 0.0 and e.state != "aim" and e.state != "stop" and e.state != "hatch" and e.type != "spore" and e.type != "clutch":   # a spore keeps its motion in e.vel: stretching it would compound
			e.boost_t = float(e.boost_t) - delta
			e.pos = prev.lerp(e.pos, 1.3)
			if def.has("fire_every") and float(e.get("freeze_t", 0.0)) <= 0.0 and not _hk_blind(e):
				e.fire_t = float(e.fire_t) - delta * 0.5   # spits sooner
		# Afterburn (Ember card): a burning bug loses HP every frame and sheds embers (every fire is lit by _ignite;
		# when its time is out, _fire_out at the end of this block puts it out or lets the cooler one under it carry on)
		if float(e.get("burn_t", 0.0)) > 0.0:
			e.burn_t = float(e.burn_t) - delta
			if _can_hurt(e):
				var bd: float = float(e.get("burn_dps", 0.0)) * delta * _elem_mult   # (fire obeys the planet s weakness like every other hit; its numbers were already coloured as if it did)
				e.hp -= bd
				stat_pilot_dmg += bd
				_count_dmg(String(e.burn_by) if float(e.get("burn_by_t", 0.0)) > time_alive else "hero", bd, e)   # a fire an evolution lit (the wake, the fire ring) goes under its name
				_show_dmg(e, bd, false, _elem_mult)
			if rng.randf() < delta * 10.0:
				sparks.append({"pos": e.pos + Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8)), "vel": Vector2(rng.randf_range(-20, 20), rng.randf_range(-70, -30)), "life": 0.35, "col": Color(1.0, 0.55, 0.2)})
			# from Afterburn level 2 the fire jumps to bugs it touches
			if _burn_level >= 2:
				e.spread_t = float(e.get("spread_t", 0.0)) - delta
				if float(e.spread_t) <= 0.0:
					e.spread_t = 0.3
					for o in enemies:
						if o != e and o.type != "spore" and float(o.get("burn_t", 0.0)) <= 0.0 and o.pos.distance_to(e.pos) < (float(e.r) + float(o.r)) * 0.75:
							_ignite(o, 1.5 + 0.75 * _burn_level, (0.004 if _is_boss(o) else 0.05) * float(o.hp_max))   # (a boss 0.4% like Afterburn itself, was 1%: 2026-12-03)
			if float(e.burn_t) <= 0.0:
				_fire_out(e)
		var e_boss: bool = _is_boss(e)   # (asked once here; a type never changes)
		if not e_boss and not e.has("flank") and not e.has("sp"):   # (a flanker comes in from just outside the side; a set-piece's bugs keep their own paths)
			e.pos.x = clampf(e.pos.x, 16.0, FIELD_W - 16.0)   # never drifts off the sides (a wave must stay killable)
			if e.pos.y < -120.0:
				e.pos.y = -120.0
				e.vel = Vector2.ZERO
		e.vel = (e.pos - prev) / maxf(delta, 0.001)
		# faster than its cruising speed (a dart, a dive): it stretches into the motion (dev153)
		var st_want: float = clampf(e.vel.length() / maxf(float(e.speed), 1.0) - 1.0, 0.0, 1.2) * 0.16
		if e.state == "stop":   # ENEMY STYLES: a Stinger's body stretches as its wings snap shut, just before the dart
			st_want = maxf(st_want, 0.15 * smoothstep(float(e.stop_len) - float(e.snap), float(e.stop_len), float(e.t_state)))
		elif e.has("dr_t"):   # ENEMY STYLES: a Mite is a rigid machine: it does not stretch on its legs
			st_want = 0.0
		e.stretch_s = lerpf(float(e.get("stretch_s", 0.0)), st_want, minf(1.0, delta * 12.0))
		# tilt and wing fold ease toward their targets so dives and hatches never snap
		var want_tilt: float = _enemy_tilt(e)   # (worked out once: it was asked twice a bug a frame)
		e.tilt_s = lerp_angle(float(e.get("tilt_s", want_tilt)), want_tilt, minf(1.0, delta * 10.0))
		var want_fold: float = 1.0 if _lunging(e) or (e.state == "hatch" and e.t < 0.45) else 0.0
		if e.state == "stop":   # ENEMY STYLES: a Stinger spreads its wings in each stop and snaps them shut (e.snap) just before the dart
			want_fold = 1.0 if float(e.t_state) > float(e.stop_len) - float(e.snap) else 0.0
		e.fold = move_toward(float(e.get("fold", want_fold)), want_fold, delta * 5.0)
		if e_boss:
			_boss_stat(e, delta)   # what the test player measures about a boss fight
			if _boss_defeat_step(e, delta, live):   # BOSS ENTRANCE AND DEFEAT: a planet boss goes down in a sequence of its own
				continue
			# the white chunk trails the real health, then catches up
			if _boss_bar_hp < e.hp or _boss_bar_hp > e.hp_max:
				_boss_bar_hp = e.hp
			var layers := _boss_layers(e)
			var was := ceili(_boss_bar_hp / e.hp_max * layers - 0.0001)
			_boss_bar_hp = move_toward(_boss_bar_hp, maxf(e.hp, 0.0), delta * e.hp_max * 0.25)
			if ceili(_boss_bar_hp / e.hp_max * layers - 0.0001) < was:
				_boss_flash = 1.0   # a layer broke
				shake = maxf(shake, 0.3)
			if _intro.is_empty():
				if e.get("arrived", false):   # her bar slides in once she can be hurt (dev164)
					_boss_bar_in = minf(_boss_bar_in + delta * 3.0, 1.0)
		if e.has("picker") and not e.has("runner") and e.hp > 0.0 and _pick_step(e, centre, delta):
			live.append(e)   # (2026-11-30: without this line a settled picker simply vanished: the habit never happened)
			continue   # it sits on the shield: it never flies into it
		if e.type == "crate":
			if e.hp <= 0.0:
				_crate_broken(e)
				continue
			if e.get("gone", false):
				continue
		if e.has("esc_hit") or e.has("hatched_out") or e.has("sp_gone"):
			continue   # a boss escort that dived into him, a clutch that hatched, a ring Scout that burst on him, a meteor that broke on the shield: gone, nothing to collect
		if e.hp <= 0.0:
			_kill(e)
			continue
		if e.has("sp"):   # SET-PIECES: never a crash into the dome, never lost off the screen's edge (their paths start out there)
			live.append(e)
			continue
		if not e_boss and not e.has("esc") and Backdrop.inside_field(centre, DOME_RX, DOME_RY, e.pos):
			if shield > 0.0 and _pulse_live <= 0.0:
				_mx.ripple(Vector2(e.pos), MotionFx.shield_col(elite, _theme_col))
			_ks_spike(e, true)   # the Research Tree: Spiked Dome (the crasher is gone: the jolt goes to the bug beside it)
			_hurt_base((RUNNER_DMG * (0.5 if _base_perks.has("plating") else 1.0)) if e.has("runner") else float(def.get("base_dmg", 10.0)))
			if _bcards.has("spiked_hull"):
				_bc_spikes(e.pos)
			if _is_diver(e):
				_burst(e.pos, 26.0, Color(1.0, 0.55, 0.3), 16)   # a kamikaze hit: bigger, hotter
				shake = maxf(shake, 0.55)
			else:
				_burst(e.pos, 14.0, Color(0.18, 0.9, 1.0), 10)
			continue
		if e.pos.y > FIELD_H + 40.0 or e.pos.x < -60.0 or e.pos.x > FIELD_W + 60.0:
			continue
		live.append(e)
	enemies = live + spawned
	spawned.clear()

# FIRE ON A BUG (2026-12-03, REVIEW-heroes-balance.md "Review fixes"): every fire is lit through here.
# The hottest fire burns until ITS OWN time runs out; a cooler one lit meanwhile waits underneath on
# its own clock (burn2_end, burn2_dps) and carries on after it for what is left. A cooler fire never
# stretches a hotter one, and a fire that is out is out (_fire_out). Before, a fire's heat outlived its
# time: every fire kept the hottest rate ever lit on the bug, so Blaze's 4 s Roar stayed lit on a boss for
# the whole fight while his claws kept touching it; and Afterburn REPLACED the fire of the stream it rides
# on, so Ember's own hotter flame (her shapes' burn_x) never burned.
func _ignite(e: Dictionary, t: float, dps: float) -> void:
	var top_t: float = float(e.get("burn_t", 0.0))
	var top_d: float = float(e.get("burn_dps", 0.0)) if top_t > 0.0 else 0.0
	if top_t > 0.0 and dps < top_d:   # cooler than the fire on it: it waits underneath
		_ignite_under(e, time_alive + t, dps)
		return
	if dps > top_d and top_t > t:   # hotter but shorter: the fire it covers carries on after it
		_ignite_under(e, time_alive + top_t, top_d)
	e.burn_t = t if dps > top_d else maxf(top_t, t)
	e.burn_dps = dps

func _ignite_under(e: Dictionary, end: float, dps: float) -> void:
	var u_end: float = float(e.get("burn2_end", 0.0))
	var u_d: float = float(e.get("burn2_dps", 0.0)) if u_end > time_alive else 0.0
	if dps < u_d:
		return   # (a third fire, cooler still: the two hotter ones are what counts)
	e["burn2_end"] = end if dps > u_d else maxf(u_end, end)
	e["burn2_dps"] = dps

# the fire on top is out: the cooler one under it carries on for what is left of its own time, else nothing burns
func _fire_out(e: Dictionary) -> void:
	var left: float = float(e.get("burn2_end", 0.0)) - time_alive
	if left > 0.0:
		e.burn_t = left
		e.burn_dps = float(e.get("burn2_dps", 0.0))
	else:
		e.burn_dps = 0.0
	e.erase("burn2_end")
	e.erase("burn2_dps")

# Spitters watch incoming bolts and sometimes sidestep one about to hit. The
# chance grows with the stage so early stages stay gentle.
func _spitter_dodge(e: Dictionary, delta: float) -> void:
	e.dodge_cd = maxf(float(e.get("dodge_cd", 0.0)) - delta, 0.0)
	e.dodge_v = float(e.get("dodge_v", 0.0)) * exp(-5.0 * delta)
	e.pos.x = clampf(e.pos.x + e.dodge_v * delta, 24.0, FIELD_W - 24.0)
	if e.dodge_cd > 0.0 or e.pos.y < 100.0 or not hive_brains:
		return
	if STYLES and not bool(FAM_DODGE[clampi(_fam(e), 0, FAM_DODGE.size() - 1)]):   # ENEMY STYLES: only the Hive (alive) and Plasma (a blink) dodge
		return
	for b in bullets:
		if b.vel.y >= 0.0 or b.pos.y < e.pos.y:
			continue
		var dt: float = (b.pos.y - e.pos.y) / -b.vel.y
		if dt > 0.45:
			continue
		var cross: float = b.pos.x + b.vel.x * dt
		if absf(cross - e.pos.x) > float(e.r) + 8.0:
			continue
		e.dodge_cd = 0.9   # one look per bolt; a missed roll still waits
		if rng.randf() < minf(0.35 + 0.05 * (stage - 1), 0.75):
			var side: float = 1.0 if e.pos.x >= cross else -1.0
			if e.pos.x < 70.0: side = 1.0
			elif e.pos.x > FIELD_W - 70.0: side = -1.0
			if STYLES and _fam(e) == 4:   # ENEMY STYLES: an Arc Caster blinks aside
				_blink_hop(e, side)
			else:
				e.dodge_v = side * 190.0
			stat_dodges += 1
		return

# a boss (the Hive Mother, the Salvage Queen, the Wrecker mini-boss): the boss bar, the arrival
# veil, the big worth, no side clamp, no base contact (StageData.ENEMIES traits "boss")
func _is_boss(e: Dictionary) -> bool:
	return StageData.is_boss(String(e.type))

func _is_boss_id(id: String) -> bool:
	return StageData.is_boss(id)

# where an enemy's shots leave it (the Spitter's mouth, a machine's nose gun)
func _muzzle_of(e: Dictionary, size: float, tilt: float) -> Vector2:
	if EnemyRig.is_machine(String(e.type)):
		return EnemyRig.machine_anchor(String(e.type), "muzzle", e.pos, size, tilt)
	return EnemyRig.anchor("spitter", "muzzle", e.pos, size, tilt)

# the kamikazes: the Diver, the Dart, the Comet
func _is_diver(e: Dictionary) -> bool:
	return String(StageData.ENEMIES[e.type].move) == "dive"

func _lunging(e: Dictionary) -> bool:
	return (_is_diver(e) or e.has("esc")) and (e.state == "dive" or e.state == "aim" or e.state == "stop")   # ("stop": ENEMY STYLES, a Stinger between darts)

# The tilt an enemy wants this frame; drawing uses e.tilt_s, which eases toward it.
func _enemy_tilt(e: Dictionary) -> float:
	if e.has("mis"):   # ENEMY STYLES: a Dart points along its curve (even while it flares, before it sets off)
		return Vector2(e.mdir).angle() + PI / 2.0
	if e.has("dr_t") and not e.has("esc"):   # ENEMY STYLES: a Mite leans into a sideways leg, upright otherwise (no wobble)
		return _mite_tilt(e)
	if _lunging(e):
		return (Vector2(e.target) - e.pos).angle() + PI / 2.0 if e.has("target") else e.vel.angle() + PI / 2.0
	if _is_boss(e):
		return 0.0
	if float(e.get("ss_lean", 0.0)) > 0.0:
		return float(e.ss_side) * 0.55   # ENEMY BRAINS: the sidestep's tell, a lean into the dash
	return clampf(e.vel.x * 0.004, -0.35, 0.35) + sin(e.t * 6.0 + e.ph) * 0.05

func _kill(e: Dictionary) -> void:
	var def: Dictionary = StageData.ENEMIES[e.type]
	if e.has("escort"):
		esc_killed += 1
	if e.has("riders"):   # SET-PIECES: a meteor shot down: its Cinder Flies tumble off as ordinary bugs
		_met_drop(e, false)
	var worth: int = 1500 if _is_boss(e) else (25 if e.type == "spore" else (150 if e.has("variant") else 100))
	score += worth
	_spawn_shards(e, def)
	_flush_dmg(int(e.id))   # the last number before it goes
	_sigp_kill(e)   # SIGNATURE POWERS: Inkwell's ink burst, Blaze's roar count
	# Shatter (Deep Freeze overcharged): a slowed bug blasts its neighbours
	if _shatter and float(e.get("slow_t", 0.0)) > 0.0 and not _is_boss(e):
		for o in enemies:
			if o != e and o.hp > 0.0 and o.pos.distance_to(e.pos) < 90.0 and _can_hurt(o):
				_count_dmg("hero", 0.35 * float(e.hp_max), o)   # (the damage list: a shatter is the hero s)
				o.hp -= 0.35 * float(e.hp_max)
				stat_pilot_dmg += 0.35 * float(e.hp_max)
		_fx_add("nova", e.pos, 55.0, 0.3, 0.0, 1.6, Color(0.7, 0.9, 1.0))
	# Afterburn overcharged: the fire jumps to the nearest bug
	if _burn_spread and float(e.get("burn_t", 0.0)) > 0.0:
		var nd := 140.0
		var nxt := {}
		for o in enemies:
			if o != e and o.hp > 0.0 and o.type != "spore" and o.pos.distance_to(e.pos) < nd:
				nd = o.pos.distance_to(e.pos)
				nxt = o
		if not nxt.is_empty():
			_ignite(nxt, 2.5, (0.004 if _is_boss(nxt) else 0.05) * float(nxt.hp_max))   # (a boss 0.4% like Afterburn itself, was 1%; it no longer cools a hotter fire: 2026-12-03)
			zaps.append({"a": e.pos, "b": nxt.pos, "life": 0.2, "seed": rng.randf() * 100.0})
		# and it leaves a burning patch that sets bugs passing through it alight
		if _fire_patches.size() < 8:
			_fire_patches.append({"pos": e.pos, "life": 2.6, "max": 2.6, "r": 44.0, "ph": rng.randf() * TAU})
	if _bcards.has("field_repairs"):   # base card: every 25 kills mend a little of the shield
		_bc_kills += 1
		if _bc_kills >= 25:
			_bc_kills = 0
			if shield > 0.0 and shield < shield_max:
				shield = minf(shield + shield_max * 0.02, shield_max)
				_pod_ping("repair_bay")
	if _bonds.has("hunter_net") and float(e.get("mark_t", 0.0)) > 0.0:   # the mark jumps to the nearest bug
		var hn = null
		var hd := 420.0
		for o in enemies:
			if o != e and float(o.hp) > 0.0 and not _is_boss(o) and o.type != "crate" and float(o.get("mark_t", 0.0)) <= 0.0 and Vector2(o.pos).distance_to(e.pos) < hd:
				hd = Vector2(o.pos).distance_to(e.pos)
				hn = o
		if hn != null:
			hn["mark_t"] = 20.0
			zaps.append({"a": Vector2(e.pos), "b": Vector2(hn.pos), "life": 0.3, "seed": rng.randf() * 100.0, "col": BOND_GOLD})   # a thin gold thread carries the mark over
			_fx_add("impact", Vector2(hn.pos), 24.0, 0.25, 0.0, 1.6, BOND_GOLD)
			_bond_sign("hunter_net", 1.0)
	# Shrapnel (card): the bug bursts into shards that hit its neighbours
	if _shrap_n > 0 and not _is_boss(e) and e.type != "spore" and (_shrap_chain or not e.get("by_shrap", false)) and _shard_q.size() < 40:
		var s_dmg: float = float(_weapon().damage) * damage_mult * _shrap_dmg
		var s_turn: float = rng.randf() * TAU
		var s_n: int = maxi(_shrap_n / 2, 2) if (_cluster and e.get("by_shrap", false)) else _shrap_n   # Cluster Storm: a bug a shard killed bursts into half as many
		for si in s_n:
			_shard_q.append({"pos": Vector2(e.pos), "vel": Vector2.RIGHT.rotated(s_turn + TAU * si / float(s_n)) * 440.0, "dmg": s_dmg, "r": 9.0, "tid": -2, "col": "cyan",
				"big": false, "pierce": false, "hits": [e.id], "spark": 0, "pierce_left": 0, "frost": false, "rail": false, "lucky": false, "shape": "pellet", "sn": si,
				"born": time_alive, "lane": 70 + si, "ttl": 0.3, "weld": 0, "shrap": true})
		if _cluster:   # Cluster Storm (evolution): the shards hunt the nearest bugs and fly further
			for ci in s_n:
				var cs: Dictionary = _shard_q[_shard_q.size() - 1 - ci]
				cs["seek"] = 7.0
				cs["ttl"] = 0.75
				cs["col"] = "gold"
				cs["evo"] = "cluster_storm"   # (the damage list)
				cs["dmg"] = float(cs.dmg) * CLUSTER_DMG * _evo_k("cluster_storm")
			_fx_add("nova", Vector2(e.pos), 46.0, 0.25, 0.0, 1.5, Color(1.0, 0.8, 0.35, 0.8))
		if _bonds.has("fallout"):   # the shards carry what the dead bug was suffering, and the hero's element
			for fi in s_n:
				var fs: Dictionary = _shard_q[_shard_q.size() - 1 - fi]
				if float(e.get("burn_t", 0.0)) > 0.0:
					fs["burn"] = true
				if float(e.get("slow_t", 0.0)) > 0.0 or float(e.get("freeze_t", 0.0)) > 0.0:
					fs["frost"] = true
				_bond_flavour(fs)
			if _bond_sign("fallout", 0.8):   # Fallout (bond): a gold puff where the bug burst, the Refinery pod blinks
				_fx_add("nova", Vector2(e.pos), 26.0, 0.3, 0.0, 2.0, BOND_GOLD)
	# Overdrive (card): kills fill the meter; full, it fires charged shots for a few seconds
	if _od_need > 0 and _od_t <= 0.0:
		_od_k += 1
		if _od_k >= _od_need:
			_od_k = 0
			_od_t = _od_len + (1.5 if _wake else 0.0)
			if _bonds.has("overhaul") and shield > 0.0:
				var oh_add: float = minf(shield_max * 0.05, shield_max - shield)
				shield += oh_add
				_pod_ping("repair_bay")
				if oh_add >= 0.5 and _bond_sign("overhaul", 4.0, false):   # Overhaul (bond): what the Repair Bay gave, over the dome
					_float_text(Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY - 16.0), "SHIELD +%d" % roundi(oh_add), BOND_GOLD)
			pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
			_fx_add("nova", soldier_pos, 80.0, 0.4, 0.0, 2.0, Color(1.0, 0.6, 0.3))
			Sfx.play("level", 1.4)
	Sfx.play("boss_kill" if _is_boss(e) else "kill", rng.randf_range(0.9, 1.1))
	kills += 1
	if String(def.move) != "spore":
		_streak_add()   # the kill streak (more coins from the bugs you kill while it runs)
	if e.has("runner"):
		_runner_caught(e)
	_kills_by[e.type] = int(_kills_by.get(e.type, 0)) + 1
	if _is_boss(e) and not e.get("mini", false):
		_hq_boss = true
	_death_burst(e.pos, float(e.r), Color(1.0, 0.8, 0.4), 12 if _is_boss(e) else 7)
	if _is_boss(e):
		hitstop = 0.18
		shake = maxf(shake, 0.8)
		_escorts_go_with(e)
	elif int(def.xp_tier) >= 1:
		hitstop = maxf(hitstop, 0.05)
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	if not e.get("boom_kill", false):   # (a bug that dies in a planet boss's burst leaves nothing that fights on)
		_ways_kill(e)   # FAMILY WAYS: a wreck to salvage, a drop of lava
		# a Drifter bursts into spore pods that drift down at the base
		for k in int(def.get("spores", 0)):
			var pod := _make_enemy(String(def.get("spawns_on_death", "spore")), e.pos)   # a Hulk bursts into Junk Bolts
			pod.vel = Vector2(rng.randf_range(-70.0, 70.0), rng.randf_range(-70.0, -30.0))
			spawned.append(pod)
	var tier: int = int(def.xp_tier)
	var count: int = 1
	if _is_boss(e):
		count = 6
	if tier < 0 or _rc_on:   # (an Expedition under its own cards drops no XP gems)
		count = 0
	for i in count:
		gems.append({"pos": e.pos + Vector2(rng.randf_range(-16, 16), rng.randf_range(-10, 10)), "tier": tier, "life": 16.0,
			"vel": Vector2(rng.randf_range(-30, 30), rng.randf_range(-60, -20))})
	# upgrade parts are counted quietly and shown on the Stage Cleared screen (Rudy: no
	# need to show them dropping)
	for kind in _part_drops(e, def):
		_parts_got[kind] = int(_parts_got.get(kind, 0)) + 1
	if _salvage and e.type != "spore":   # Salvage overcharged (talent card): every 10th kill drops a part
		_salvage_n += 1
		if _salvage_n % 10 == 0:
			var kind := "core" if _salvage_n % 100 == 0 else ("cell" if _salvage_n % 30 == 0 else "alloy")
			_parts_got[kind] = int(_parts_got.get(kind, 0)) + 1
			_float_text(e.pos + Vector2(0, -20), "+1 %s" % Parts.KINDS[kind].name, Parts.KINDS[kind].color)
	# coins drop as pickups too (Rudy, dev108: gems = XP, coins = money); the boss showers them
	var ncoins: int = mini(int(def.coins), 10)   # a boss drops 10 coins worth her full reward between them
	for i in ncoins:
		gems.append({"pos": e.pos + Vector2(rng.randf_range(-14, 14), rng.randf_range(-8, 8)), "tier": 0, "coin": true, "life": 16.0,
			"value": float(def.coins) / float(ncoins) * _streak_mult() / (1.0 if _is_boss(e) else _crowd(CROWD) * _heat_n()),
			"vel": Vector2(rng.randf_range(-45, 45), rng.randf_range(-75, -30))})

func _update_gems(delta: float) -> void:
	var live: Array = []
	for g in gems:
		g.life -= delta
		var d: float = g.pos.distance_to(soldier_pos)
		g.pull = d < magnet_radius or _vacuum_t > 0.0   # end of a wave: everything flies in
		if g.pull:
			# (faster the closer it gets; never negative, so far-off pickups also come in)
			g.pos = g.pos.move_toward(soldier_pos, (320.0 + maxf(magnet_radius - d, 0.0) * 4.0 + (380.0 if _vacuum_t > 0.0 else 0.0)) * delta)
		else:
			g.vel.y = minf(g.vel.y + 70.0 * delta, 55.0)
			g.vel.x *= pow(0.98, delta * 60.0)   # (per second, as it felt at 60 fps: the same drift at any frame rate)
			g.pos += g.vel * delta

		if d < 16.0 and g.has("part"):
			_parts_got[g.part] = int(_parts_got.get(g.part, 0)) + 1
			_float_text(soldier_pos + Vector2(0, -40), "+1 %s" % Parts.KINDS[g.part].name, Parts.KINDS[g.part].color)
			_fx_add("spark", g.pos, 26.0, 0.25, 0.0, 1.8, Parts.KINDS[g.part].color)
			continue
		# COINS STAY OFF THE SCREEN (Rudy 2026-11-25: they filled it and hid the bugs): a coin is banked the
		# moment it would have dropped, and the end screen shows the total. Only the XP gems are on the field.
		if g.get("coin", false) and not COINS_ON_SCREEN:
			_coins_f += float(g.get("value", 1.0)) * _coin_mult * _evo_lode(g)
			coins_earned = int(_coins_f)
			continue
		if d < 16.0 and g.get("coin", false):
			_coins_f += float(g.get("value", 1.0)) * _coin_mult * _evo_lode(g)   # Mother Lode: every 10th is worth five
			Sfx.play_rising("coin")
			coins_earned = int(_coins_f)
			_fx_add("spark", g.pos, 18.0, 0.2, 0.0, 1.7, Color(1.0, 0.85, 0.35))
			continue
		if d < 16.0:
			_gain_xp(float(StageData.GEM_XP[g.tier]) * _gem_xp_mult / (_crowd(CROWD) * _heat_n()))
			_gems_got += 1
			if _sticky > 0.0:   # Sticky Fingers (Patch): every gem he grabs charges his ability a little
				_ult_t = maxf(_ult_t - _sticky, 0.0)
			_sigp_gem()   # SIGNATURE POWERS: Patch's scrap bolt
			Sfx.play_rising("gem")
			if _gem_shield:
				shield = minf(shield + 1.0, shield_max)   # Magnet overcharged
			if _barrage:
				_barrage_n += 1
				if _barrage_n >= 10:
					_barrage_n = 0
					_gem_barrage()
			_burst(soldier_pos, 4.0, StageData.GEM_COLORS[g.tier], 3)
			_fx_add("spark", g.pos, 20.0 + 4.0 * g.tier, 0.2, 0.0, 1.7, StageData.GEM_COLORS[g.tier])   # pop
			continue
		if (g.life <= 0.0 or g.pos.y > BASE_Y - DOME_RY * 0.5) and _vacuum_t <= 0.0:
			continue
		live.append(g)
	gems = live

func _gain_xp(amount: float) -> void:
	if _rc_on:   # an Expedition under its own cards: nothing levels inside a fight
		return
	run_xp += amount
	if _boss_falling:   # her rain of gems as the stage ends opens no pick (kept: an Expedition's next wave levels on its first gem)
		return
	var need := _xp_need()
	if run_xp >= need:
		run_xp -= need
		run_level += 1
		Sfx.play("level")
		pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
		if _outro_t < 0.0 and not stage_cleared:   # (the gems that fly in as the stage ends open no pick)
			_open_cards()

func _xp_need() -> float:
	# cards build up over the whole stage (they reset only when a new stage starts). Rudy
	# (dev209 playtest): they came too fast (level 11 by the end of stage 5), so each level asks
	# for more gem XP and the climb steepens past 14: a short stage ends near level 7, a long
	# late one near 13-14, and each pick matters more.
	var base := 8.0 + 7.0 * (run_level - 1)
	if run_level > XP_STEEP:
		base *= pow(1.5, run_level - XP_STEEP)
	if run_level == 1:
		base *= _hc_first   # Head Start (a hero chip): the first pick comes sooner
	if stage >= GENTLE_FROM and run_level <= EARLY_PICKS:   # the first picks of a later stage come sooner (2026-12-02)
		base *= EARLY_XP
	return base * _xp_cut


# ------------------------------------------------------------------ damage, effects, end

func _hurt_base(amount: float, soft: bool = false) -> void:   # soft = a small steady nibble (a Hive picker): no jolt, no card or perk fires
	if _preview or _outro_t >= 0.0 or stage_cleared or game_over or _boss_falling:   # the stage is won (or over), or its planet boss is going down: a glob still falling does nothing (sweep 2026-12-02)
		return
	if soft:
		if _pulse_live > 0.0:
			return
		amount *= (1.0 - _base_dr) * _base_hit() * ((1.0 - _shield_dr) if shield > 0.0 else 1.0)
		_took_damage = true
		if shield > amount:
			shield -= amount
		elif shield > 0.0:   # the nibble that breaks the shield: the break has its own moments. (It went the hard way, where the cuts
			shield = 0.0     # came off a second time and left a sliver: the next pecks jolted, fired Reflective Barrier, spent Bastion Plate.)
			hit_t = 0.0
			_shield_broke()
		else:
			hull = maxf(hull - amount, 0.0)
			_ks_stand()
		return
	if _pulse_live > 0.0:   # the Core Pulse stands: nothing gets through
		_pulse_blocked += 1
		_pulse_flash = maxf(_pulse_flash, 0.35)
		return
	if _evo_plate():   # Bastion Plate (Hull Plating Lv.10): the first hit of a wave does nothing
		return
	amount *= (1.0 - _base_dr) * _base_hit()   # gear milestones (Chest); bugs hit the base harder (dev272)
	if (_bcards.has("reflective_barrier") or _bonds.has("mirror_dome")) and shield > 0.0:
		_bc_reflect()
	hit_t = 0.0
	_took_damage = true
	shake = maxf(shake, 0.45 if shield <= 0.0 else 0.3)
	_buzz(25)
	if shield > 0.0 and _shield_dr > 0.0:
		amount *= 1.0 - _shield_dr
	if shield > 0.0:
		Sfx.play("shield")
		shield = maxf(shield - amount, 0.0)
		if shield <= 0.0:
			_shield_broke()
	else:
		Sfx.play("hull")
		hull = maxf(hull - amount, 0.0)
		_ks_stand()   # the Research Tree: Last Stand

# the shield has just gone down (a crash, or the peck that finishes it): its own moments
func _shield_broke() -> void:
	Sfx.play("shield_break")
	_evo_aegis()   # Aegis Dome (Shield Generator Lv.10): the breaking shield bursts
	if _base_perks.has("shield_gen") and not _dome_used:   # Shield Generator Lv.5: it comes back once
		_dome_used = true
		_pod_ping("shield_gen")
		shield = shield_max * 0.3
		_fx_add("nova", Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY * 0.5), 220.0, 0.6, 0.0, 2.2, Color(0.31, 0.88, 1.0))
		_float_text(Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY - 30.0), "EMERGENCY SHIELD", Color(0.5, 0.92, 1.0), true)
		return
	_mx.shatter(Vector2(FIELD_W * 0.5, BASE_Y), DOME_RX, DOME_RY, MotionFx.shield_col(elite, _theme_col))   # Luna s shell bursts into its eight shards (only when it stays down: not on the Lv.5 save)
	if _bastion:
		_bastion_blast()

# true = the hit landed (a dodge, the Guard drone, Out of Phase, the moments after a hit and a won stage stop it)
func _hurt_pilot(amount: float = GOO_DMG) -> bool:
	if _preview or _outro_t >= 0.0 or stage_cleared or game_over or _boss_falling:   # the stage is won (or its planet boss is going down): he cannot dodge in his closing flight, so nothing lands (sweep 2026-12-02)
		return false
	if inv_t > 0.0:
		return false
	if _ult_live > 0.0 and _ult_kind == "phase" and _live_ups >= 3:   # Out of Phase (Hollow s third upgrade)
		return false
	if _dodge > 0.0 and rng.randf() < _dodge:   # Decoy (Mirage): this one hit the wrong fox
		inv_t = 0.35
		_fx_add("impact", soldier_pos + Vector2(rng.randf_range(-26.0, 26.0), rng.randf_range(-10.0, 10.0)), 30.0, 0.3, rng.randf() * TAU, 1.6, Shots.colours(_shot_key)[1])
		return false
	if _hc_evade > 0.0 and rng.randf() < _hc_evade:   # Evasive (a hero chip): this one misses him
		_hc_evaded = true   # (a caller that touches him every frame, an escort's dive, reads this so the miss stands: no re-roll next frame)
		return false
	if _support_blocks():   # the Guard drone takes this one
		return false
	if _sigp_block():   # SIGNATURE POWERS: Tundra's ice shell takes this one
		return false
	inv_t = 1.0 * _recovery
	_hurt_edge_t = HURT_EDGE_T   # the red edge, from this moment (it read inv_t, which no longer reached its start)
	if _rig_view:
		_rig_view.hit()   # he flinches and flashes
	_buzz(45)
	_streak_break()   # a hit ends the kill streak
	var dmg := amount * _enemy_hit() * (1.0 - _def)   # DEF takes its share off; bugs hit harder (dev272)
	pilot_hp = maxf(pilot_hp - dmg, 0.0)
	# Second Wind (talent card): once a fight, the blow that would finish him heals him instead
	if pilot_hp <= 0.0 and _second_wind > 0:
		pilot_hp = pilot_hp_max * float(WIND_HP[clampi(_second_wind - 1, 0, 4)])
		_second_wind = 0
		_wind_used = true   # (a later level of the card does not bring it back: _pick_card, _draw_levels)
		inv_t = 2.0
		_fx_add("nova", soldier_pos, 120.0, 0.6, 0.0, 2.2, Color(0.6, 1.0, 0.7))
		_float_text(soldier_pos + Vector2(0, -60), "SECOND WIND", Color(0.6, 1.0, 0.7), true)
		Sfx.play("shield")
		shake = maxf(shake, 0.4)
		return true
	Sfx.play("hurt")
	if pilot_hp < pilot_hp_max * 0.3: Sfx.play("low_hp")   # two beeps, at most every 2.6 s
	_hp_lost += dmg
	_took_damage = true
	shake = maxf(shake, 0.7)
	_burst(soldier_pos, 16.0, Color(1.0, 0.35, 0.42), 10)
	_float_text(soldier_pos + Vector2(0, -30), "-%d" % roundi(dmg), Color(1.0, 0.4, 0.45))
	return true

func _burst(p: Vector2, radius: float, col: Color, count: int = 7) -> void:
	rings.append({"pos": p, "life": 0.4, "max": 0.4, "r": radius * 2.6, "col": col})
	for k in count:
		sparks.append({"pos": p, "vel": Vector2(rng.randf_range(-120, 120), rng.randf_range(-120, 120)), "life": 0.4, "col": col})

# AN ENEMY'S DEATH (Luna's job 5). Without her pictures: exactly _burst (the thin ring and the dots). With them:
# her five pop frames over the same 0.4 s, as big as the ring grew, tinted the same colour, and the sparks fly
# the same way as her spark pictures. The random numbers drawn are the same as _burst's, so nothing else changes.
func _death_burst(p: Vector2, radius: float, col: Color, count: int = 7) -> void:
	if _pop_tex.is_empty():
		_burst(p, radius, col, count)
		return
	_pops.append({"pos": p, "life": 0.4, "max": 0.4, "r": radius * 2.6, "col": col})
	for k in count:
		var v := Vector2(rng.randf_range(-120, 120), rng.randf_range(-120, 120))
		var s := {"pos": p, "vel": v, "life": 0.4, "col": col}
		if not _dspark_tex.is_empty():
			s["pic"] = (k + int(absf(v.x) + absf(v.y))) % _dspark_tex.size()   # (from the throw itself: no extra random number)
		sparks.append(s)

static func _death_load() -> void:
	if _death_loaded:
		return
	_death_loaded = true
	for i in 5:
		var pp := "res://fx/death/pop_%d.png" % i
		if ResourceLoader.exists(pp):
			_pop_tex.append(load(pp) as Texture2D)
	for i in 4:
		var sp := "res://fx/death/sparks_%d.png" % i
		if ResourceLoader.exists(sp):
			_dspark_tex.append(load(sp) as Texture2D)

# on the light layer: the pop frame for how far along it is, then the spark pictures, each turned the way it flies
func _draw_death_pops() -> void:
	if _pops.is_empty() and _dspark_tex.is_empty():
		return
	var n := _pop_tex.size()
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for r in _pops:
		var k: float = 1.0 - float(r.life) / float(r.max)
		var w: float = float(r.r) * 2.0 * (0.45 + 0.55 * sqrt(k))   # it bursts OUT: small flash, the puff grows (fast first) to the ring's old size
		var c: Color = r.col
		_fx.draw_texture_rect(_pop_tex[mini(int(k * n), n - 1)], Rect2(Vector2(r.pos) - Vector2(w, w) * 0.5, Vector2(w, w)), false, Color(c.r, c.g, c.b, 1.0 - 0.35 * k))
	if _dspark_tex.is_empty():
		return
	var h := DEATH_SPARK_PX * 0.5
	for s in sparks:
		if not s.has("pic"):
			continue
		var sc: Color = s.col
		_fx.draw_set_transform(Vector2(s.pos), Vector2(s.vel).angle(), Vector2.ONE)
		_fx.draw_texture_rect(_dspark_tex[int(s.pic)], Rect2(-h, -h, DEATH_SPARK_PX, DEATH_SPARK_PX), false, Color(sc.r, sc.g, sc.b, clampf(float(s.life) * 2.5, 0.0, 1.0)))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _fx6_load() -> void:
	if _fx6_loaded:
		return
	_fx6_loaded = true
	for n in FX6_AB:
		var fr: Array[Texture2D] = []
		for i in int(FX6_AB[n]):
			var p := "res://fx/ability/%s.png" % (String(n) if int(FX6_AB[n]) == 1 else "%s_%d" % [n, i])
			if ResourceLoader.exists(p):
				fr.append(load(p) as Texture2D)
		if not fr.is_empty():
			_ab_tex[n] = fr
	for i in 6:
		var bp := "res://fx/boss/blast_%d.png" % i
		if ResourceLoader.exists(bp):
			_blast_tex.append(load(bp) as Texture2D)
	if ResourceLoader.exists("res://fx/boss/shock.png"):
		_shock_tex = load("res://fx/boss/shock.png") as Texture2D
	for i in 4:
		var dp := "res://fx/boss/debris_%d.png" % i
		if ResourceLoader.exists(dp):
			_debris_tex.append(load(dp) as Texture2D)

static func _fx7_load() -> void:
	if _fx7_loaded:
		return
	_fx7_loaded = true
	for n in FX7_PICS:
		var fr: Array[Texture2D] = []
		for i in int(FX7_PICS[n]):
			var p := "res://fx/%s.png" % (String(n) if int(FX7_PICS[n]) == 1 else "%s_%d" % [n, i])
			if ResourceLoader.exists(p):
				fr.append(load(p) as Texture2D)
		if fr.size() == int(FX7_PICS[n]):   # a set with a frame missing is not used (it would jump)
			_fx7[String(n).get_file()] = fr

# one job-7 picture (frame i, looping); null = not painted: keep today's look
static func _fx7_pic(n: String, i: int = 0) -> Texture2D:
	var fr: Array = _fx7.get(n, [])
	return null if fr.is_empty() else fr[posmod(i, fr.size())]

# a job-7 picture as a plain light effect (_fx_add: grows, fades), else the old nova ring as it was
func _fx7_add(n: String, pos: Vector2, size: float, life: float, grow: float, col: Color, pic_k: float, pic_grow: float = -1.0) -> void:
	var t := _fx7_pic(n)
	if t == null:
		_fx_add("nova", pos, size, life, 0.0, grow, col)
		return
	var key := "fx7_" + n
	if not _fx_tex.has(key):
		_fx_tex[key] = t
	_fx_add(key, pos, size * pic_k, life, 0.0, grow if pic_grow < 0.0 else pic_grow, Color.WHITE)   # her own colours

# War Machine's missiles with her pictures: each flies from the core to its bug (a salvo, MISSILE_GAP apart) and
# bursts there. The damage is done at the press as before; only the look is spread over the flight.
# The missile follows its bug while the bug lives (_fx7_step), so it lands on it, not where it stood at the press;
# a bug already finished keeps the last spot. blast = false: a later missile on the same bug lands without its
# own burst (a lone boss would otherwise stack twelve additive bursts on one spot).
func _fx7_missile(k: int, e: Dictionary, blast: bool) -> void:
	var eye := Backdrop.core_eye(FIELD_W, BASE_Y)
	var side: float = (float(k % 4) - 1.5) / 1.5   # fanned out left and right (no random number drawn)
	_fx7_live.append({"kind": "missile", "born": time_alive + k * MISSILE_GAP, "from": eye + Vector2(side * 14.0, -18.0),
		"via": eye + Vector2(side * 70.0, -150.0), "to": Vector2(e.pos), "e": e, "k": k, "blast": blast})

func _fx7_bez(m: Dictionary, t: float) -> Vector2:
	var a: Vector2 = m.from
	var b: Vector2 = m.via
	var c: Vector2 = m.to
	return a.lerp(b, t).lerp(b.lerp(c, t), t)

# the moments done: dropped (called each frame from _update_pulse)
func _fx7_step() -> void:
	if _fx7_live.is_empty():
		return
	for m in _fx7_live:   # a missile still in the air follows its bug while the bug lives; on landing its spot stays
		if String(m.kind) == "missile" and m.has("e") and time_alive - float(m.born) < MISSILE_FLY:
			var me: Dictionary = m.e
			if float(me.get("hp", 0.0)) > 0.0:
				m.to = Vector2(me.pos)
	_fx7_live = _fx7_live.filter(func(m): return time_alive - float(m.born) < float({"missile": MISSILE_FLY + 0.35, "bastion": 0.8, "flare": 0.45}.get(String(m.kind), 1.0)))

# the solid missiles (normal layer, over the bugs): nose along the flight
func _draw_fx7_solid() -> void:
	var mt := _fx7_pic("missile")
	if mt == null:
		return
	var w: float = MISSILE_LEN * mt.get_width() / mt.get_height()
	for m in _fx7_live:
		if String(m.kind) != "missile":
			continue
		var t: float = (time_alive - float(m.born)) / MISSILE_FLY
		if t < 0.0 or t >= 1.0:
			continue
		var p := _fx7_bez(m, t)
		var dir := (_fx7_bez(m, minf(t + 0.05, 1.0)) - _fx7_bez(m, maxf(t - 0.05, 0.0))).normalized()
		draw_set_transform(p, dir.angle() + PI * 0.5, Vector2.ONE)   # her missile flies nose UP
		draw_texture_rect(mt, Rect2(-w * 0.5, -MISSILE_LEN * 0.5, w, MISSILE_LEN), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# the light of job 7 (additive layer): the pulse wave, the bastion arc, the missiles' flames and bursts, the cast
func _draw_fx7() -> void:
	var eye := Backdrop.core_eye(FIELD_W, BASE_Y)
	var pw := _fx7_pic("pulse_wave")
	if _pulse_flash > 0.0 and pw != null:   # the Core Pulse's shock ring (it was a drawn circle), as wide as that circle
		var cyan := _pulse_col().lerp(Color(0.31, 0.88, 1.0), 0.25)
		var r: float = 21.0 + 150.0 * (1.0 - pow(_pulse_flash, 3.0))
		var d: float = r * 2.0 / FX7_WAVE_RING
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_fx.draw_texture_rect(pw, Rect2(eye - Vector2(d, d) * 0.5, Vector2(d, d)), false, Color(cyan.lerp(Color.WHITE, 0.15), minf(_pulse_flash * 1.3, 1.0)))
	for m in _fx7_live:
		var age: float = time_alive - float(m.born)
		match String(m.kind):
			"bastion":   # Fortress: her arc rises off the core and spreads, fading
				var bt := _fx7_pic("bastion_wave")
				var k: float = clampf(age / 0.8, 0.0, 1.0)
				var w: float = lerpf(260.0, 760.0, 1.0 - (1.0 - k) * (1.0 - k))
				var h: float = w * bt.get_height() / bt.get_width()
				_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				_fx.draw_texture_rect(bt, Rect2(eye.x - w * 0.5, eye.y + 30.0 - h, w, h), false, Color(1, 1, 1, pow(1.0 - k, 1.2)))
			"missile":
				var t: float = age / MISSILE_FLY
				if t < 0.0:
					continue
				if t < 1.0:   # the flame under the missile, flickering through her three frames
					var ft := _fx7_pic("missile_flame", int(time_alive * 24.0) + int(m.k))
					if ft != null:
						var p := _fx7_bez(m, t)
						var dir := (_fx7_bez(m, minf(t + 0.05, 1.0)) - _fx7_bez(m, maxf(t - 0.05, 0.0))).normalized()
						var fl: float = MISSILE_LEN * 0.75
						var fw: float = fl * ft.get_width() / ft.get_height()
						_fx.draw_set_transform(p, dir.angle() + PI * 0.5, Vector2.ONE)
						_fx.draw_texture_rect(ft, Rect2(-fw * 0.5, MISSILE_LEN * 0.36, fw, fl), false)   # her flame's base at its top, on the tail
				elif bool(m.get("blast", true)):   # the burst where it lands (the old blast's size and life: 46 px growing x1.8 over 0.35 s)
					var bk: float = clampf((t - 1.0) * MISSILE_FLY / 0.35, 0.0, 1.0)
					var bl := _fx7_pic("missile_blast")
					var bw: float = 46.0 * 1.3 * lerpf(1.0, 1.8, 1.0 - (1.0 - bk) * (1.0 - bk))
					_fx.draw_set_transform(Vector2(m.to), float(m.k) * 1.3, Vector2.ONE)
					if bl != null:
						_fx.draw_texture_rect(bl, Rect2(-bw * 0.5, -bw * 0.5, bw, bw), false, Color(1, 1, 1, pow(1.0 - bk, 1.2)))
					else:
						var nv: Texture2D = _fx_tex["nova"]
						var nw: float = bw / 1.3 * _nova_k
						_fx.draw_texture_rect(nv, Rect2(-nw * 0.5, -nw * 0.5, nw, nw), false, Color(_pulse_col(), pow(1.0 - bk, 1.2)))
			"flare":   # the hero's cast: her flare bursts up from him, three frames
				var k: float = clampf(age / 0.45, 0.0, 1.0)
				var ft := _fx7_pic("flare", mini(int(k * 3.0), 2))
				var fh: float = float(m.h)
				var fw: float = fh * ft.get_width() / ft.get_height()
				var c: Color = m.col
				var a: float = 1.0 if k < 0.6 else (1.0 - k) / 0.4
				_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				_fx.draw_texture_rect(ft, Rect2(soldier_pos.x - fw * 0.5, soldier_pos.y + 22.0 - fh, fw, fh), false, Color(c.lerp(Color.WHITE, 0.2), a))
	# the hero's aura: her four frames looping round him while his cast (or his timed move) lasts
	if time_alive < _aura7_end and pilot_hp > 0.0:
		var at := _fx7_pic("aura", int(time_alive * 12.0))
		if at != null:
			var left: float = _aura7_end - time_alive
			var a: float = minf(left / 0.3, 1.0) * clampf((time_alive - _aura7_start) / 0.15, 0.0, 1.0)
			var aw := 104.0
			var ah: float = aw * at.get_height() / at.get_width()
			var col: Color = Heroes.element_color(Heroes.element_of(_hero_id))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_fx.draw_texture_rect(at, Rect2(soldier_pos.x - aw * 0.5, soldier_pos.y + 16.0 - ah * FX7_AURA_MID, aw, ah), false, Color(col.lerp(Color.WHITE, 0.2), 0.85 * a))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# one ability picture's frame list (empty = not painted yet: draw the stand-in)
func _ab_pic(n: String) -> Array:
	return _ab_tex.get(n, [])

# THE BOSS BURST with Luna's pictures (light layer): her six blast frames over BOSS_BLAST_T, her shock picture in
# place of each wide ring (same size, same fade), her debris on the burst's thrown pieces turning as they fly
func _draw_boss_fx() -> void:
	if _boss_fx.is_empty() and _debris_tex.is_empty():
		return
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for r in _boss_fx:
		var k: float = 1.0 - float(r.life) / float(r.max)
		if String(r.kind) == "blast":
			var n := _blast_tex.size()
			var w: float = BOSS_BLAST_PX * (0.4 + 0.6 * sqrt(k))
			_fx.draw_texture_rect(_blast_tex[mini(int(k * n), n - 1)], Rect2(Vector2(r.pos) - Vector2(w, w) * 0.5, Vector2(w, w)), false, Color(1, 1, 1, clampf((1.0 - k) * 3.0, 0.0, 1.0)))
		else:   # the shock: as wide as the old ring at this moment (its picture's ring sits inside a soft edge)
			var d: float = float(r.r) * k * 2.0 * 1.15
			var c: Color = r.col
			_fx.draw_texture_rect(_shock_tex, Rect2(Vector2(r.pos) - Vector2(d, d) * 0.5, Vector2(d, d)), false, Color(c.r, c.g, c.b, (1.0 - k) * 0.7))
	if _debris_tex.is_empty():
		return
	var h := DEBRIS_PX * 0.5
	for s in sparks:
		if not s.has("deb"):
			continue
		var sc: Color = s.col
		_fx.draw_set_transform(Vector2(s.pos), float(s.deb) * 1.7 + (0.4 - float(s.life)) * 9.0, Vector2.ONE)
		_fx.draw_texture_rect(_debris_tex[int(s.deb) % _debris_tex.size()], Rect2(-h, -h, DEBRIS_PX, DEBRIS_PX), false, Color(sc.r, sc.g, sc.b, clampf(float(s.life) * 2.5, 0.0, 1.0)))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _float_text(p: Vector2, text: String, col: Color, big: bool = false) -> void:
	floaters.append({"pos": p + Vector2(rng.randf_range(-6, 6), 0), "text": text, "life": 1.1 if big else (2.2 if text.length() > 8 else 0.9), "col": col, "big": big})

# ---- THE FIGHT'S ANNOUNCEMENTS TAKE TURNS (Luna's review of dev476, 2026-12-05; REVIEW-fight-top.md)
# The "RUNNER!" banner ran over the NEW ENEMY card and neither could be read. Every screen-wide announcement now
# goes through _announce: one at a time, the NEW ENEMY / NEW VARIANT card first when two want the screen, the rest
# waiting in a short queue in order of urgency (ANN_ORDER). A waiting one that no longer matters is dropped (its
# runner is gone, its circle has struck, its crate is broken, its wave is over, or it waited ANN_WAIT); a once-ever
# lesson is only marked as taught when it is SHOWN, so a dropped one comes back with the next runner or circle.
# The screen is busy while a banner shows, the card shows, a boss makes her entrance or a mini-boss her stripe, the
# ability lesson runs, the first fight's DRAG TO FLY tip or the stage's star box is up (a WAVE banner sits with those
# two: it was made to). The fight's twists (their lines under the bar) are one too: they ran under the NEW ENEMY card
# in the capture of stage 12. STAGE CLEAR clears everything and shows at once. Little pops on a bug, the hero or the base
# (a crit, POISONED, SHIELD +12, EMERGENCY SHIELD) stay where they happen: they are not announcements.
const ANN_WAIT := 6.0       # seconds a banner may wait before it no longer matters
const ANN_MAX := 4          # banners waiting at most (NEW ENEMY cards are never dropped for room)
const ANN_LIFE := 1.1       # a banner's time on screen (a big floater's life)
const ANN_ORDER := {"clear": 0, "intro": 1, "hazard": 2, "runner": 3, "supply": 4, "wave": 5, "twists": 6}
const TWIST_LIFE := 5.0     # the fight's twists (a trial's or today's pair: their lines under the bar) on screen
const TWIST_WAIT := 20.0    # ...and how long they may wait their turn (they matter the whole fight)
var _ann_q: Array = []      # waiting: {kind, lines: [[pos, text, col], ...], at, seen, wave, data}
var _ann_hold := 0.0        # seconds left on the banner showing now
var _ann_now := ""          # the kind of the banner showing now

func _announce(kind: String, lines: Array, seen: String = "", data: Dictionary = {}) -> void:
	if _preview:
		return
	var item := {"kind": kind, "lines": lines, "at": time_alive, "seen": seen, "wave": wave_index, "data": data}
	if kind == "clear":   # the fight is won: nothing else matters now
		if _ann_now == "clear" and _ann_hold > 0.0:
			return   # (it was asked for on each of the outro's first frames: three stacked)
		_ann_q.clear()
		_intro = {}
		_ann_show(item)
		return
	if kind != "intro":
		for q in _ann_q:
			if String(q.kind) == kind:   # one of a kind waits: the newer replaces it
				_ann_q.erase(q)
				break
	if _ann_q.is_empty() and not _ann_busy(kind):
		_ann_show(item)
		return
	_ann_q.append(item)
	_ann_q.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var oa: int = int(ANN_ORDER.get(String(a.kind), 9))
		var ob: int = int(ANN_ORDER.get(String(b.kind), 9))
		return oa < ob if oa != ob else float(a.at) < float(b.at))
	while _ann_q.size() > ANN_MAX and String(_ann_q.back().kind) != "intro":
		_ann_q.pop_back()

# a NEW ENEMY / NEW VARIANT card ({id, t[, variant]}) takes its turn
func _ann_intro(card: Dictionary) -> void:
	_announce("intro", [], "", card)

func _ann_show(item: Dictionary) -> void:
	var seen: String = String(item.seen)
	if seen != "" and not _seen.has(seen):
		_seen.append(seen)   # a once-ever lesson counts as taught once it is on screen
		_write_save({"seen_enemies": _seen})
	if String(item.kind) == "intro":
		_intro = (item.data as Dictionary).duplicate()
		_intro.t = 0.0
		return
	if String(item.kind) == "twists":   # drawn by _draw_hud while it holds the screen
		_ann_hold = TWIST_LIFE
		_ann_now = "twists"
		return
	for ln in item.lines:
		_float_text(ln[0], String(ln[1]), ln[2], true)
	_ann_hold = ANN_LIFE
	_ann_now = String(item.kind)

func _ann_waiting(kind: String) -> bool:
	for q in _ann_q:
		if String(q.kind) == kind:
			return true
	return false

func _ann_busy(kind: String) -> bool:
	if kind == "clear":
		return false
	if picking or paused or _ann_hold > 0.0 or not _intro.is_empty():
		return true
	if _lesson == 2 or _lesson == 3:
		return true
	for e in enemies:
		if e.has("enter") or (e.has("intro") and float(e.get("t", 0.0)) < BOSS_INTRO_T):
			return true   # a boss's entrance or a mini-boss's stripe has the screen
	if kind != "wave" and (_move_tip > 1.0 or _objectives_up()):
		return true
	return false

# the stage's star box (_draw_objectives_banner) is on screen
func _objectives_up() -> bool:
	return time_alive <= 4.6 and not (stage_cleared or game_over or horde or boss_rush) and _move_tip <= 0.0

func _ann_stale(q: Dictionary) -> bool:
	var kind: String = String(q.kind)
	if kind == "intro":
		return false
	if kind == "twists":
		return time_alive - float(q.at) > TWIST_WAIT
	if time_alive - float(q.at) > ANN_WAIT:
		return true
	match kind:
		"runner":
			if not _lanes.is_empty():
				return false
			for e in enemies:
				if e.has("runner"):
					return false
			return true
		"hazard":
			return _strikes.is_empty()
		"supply":
			for e in enemies:
				if e.type == "crate":
					return false
			return true
		"wave":
			return int(q.wave) != wave_index
	return false

func _ann_tick(delta: float) -> void:
	_ann_hold = maxf(_ann_hold - delta, 0.0)
	if _ann_hold <= 0.0:
		_ann_now = ""
	if _ann_q.is_empty():
		return
	if _outro_t >= 0.0 or stage_cleared or game_over:
		_ann_q.clear()
		return
	var keep: Array = []
	for q in _ann_q:
		if not _ann_stale(q):
			keep.append(q)
	_ann_q = keep
	if not _ann_q.is_empty() and not _ann_busy(String(_ann_q[0].kind)):
		_ann_show(_ann_q.pop_front())

func _ann_reset() -> void:
	_intro = {}
	_ann_q.clear()
	_ann_hold = 0.0
	_ann_now = ""

# Damage numbers (Rudy, dev172): a crit shows at once, big and gold; everything else on a bug
# adds up for a quarter second and shows as one small number, coloured by the element: orange
# when the hero is strong here (no element is resisted since 2026-12-07: no grey numbers).
func _show_dmg(e: Dictionary, dmg: float, crit: bool, mult: float = 1.0) -> void:
	if not _dmg_numbers:
		return
	if dmg <= 0.0:
		return
	if crit:
		_float_text(e.pos + Vector2(0, -float(e.r) - 10.0), str(roundi(dmg * DMG_SHOW)), Color(1.0, 0.82, 0.32), true)
		return
	var a: Dictionary = _dmg_acc.get(int(e.id), {"v": 0.0, "t": time_alive, "m": mult})
	a.v = float(a.v) + dmg
	a.pos = e.pos + Vector2(0, -float(e.r) - 6.0)
	_dmg_acc[int(e.id)] = a

func _dmg_col(mult: float) -> Color:
	if mult > 1.01:
		return Color(1.0, 0.6, 0.25)
	return Color(0.95, 0.97, 1.0, 0.9)

# show what a bug has taken so far (its id; -1 = every bug whose batch is due)
func _flush_dmg(id: int = -1) -> void:
	var done: Array = []
	for k in _dmg_acc:
		var a: Dictionary = _dmg_acc[k]
		if int(k) == id or (id < 0 and time_alive - float(a.t) >= DMG_BATCH):
			if float(a.v) * DMG_SHOW >= 0.5:
				_float_text(Vector2(a.get("pos", Vector2.ZERO)), str(roundi(float(a.v) * DMG_SHOW)), _dmg_col(float(a.get("m", 1.0))))
			done.append(k)
	for k in done:
		_dmg_acc.erase(k)

func _step_effects(delta: float) -> void:
	_flush_dmg()
	_mx.step(delta)
	var live_fx: Array = []
	for f in fxs:
		f.life -= delta
		if f.has("vel"):   # a loose bit of ice or ember flies on and slows
			f.pos += Vector2(f.vel) * delta
			f.vel = Vector2(f.vel) * maxf(1.0 - 3.0 * delta, 0.0)
			f.rot = float(f.rot) + float(f.get("spin", 0.0)) * delta
		if f.life > 0.0:
			live_fx.append(f)
	fxs = live_fx
	var live: Array = []
	for s in sparks:
		s.pos += s.vel * delta
		s.vel *= pow(0.92, delta * 60.0)   # (per second, as tuned at 60 fps: a spark flies as far at 30, 60 or 120 fps, and slows with the world in a hitstop)
		s.life -= delta
		if s.life > 0.0:
			live.append(s)
	sparks = live
	live = []
	for r in rings:
		r.life -= delta
		if r.life > 0.0:
			live.append(r)
	rings = live
	if not _pops.is_empty():
		live = []
		for r in _pops:
			r.life -= delta
			if r.life > 0.0:
				live.append(r)
		_pops = live
	if not _boss_fx.is_empty():
		live = []
		for r in _boss_fx:
			r.life -= delta
			if r.life > 0.0:
				live.append(r)
		_boss_fx = live
	live = []
	for f in floaters:
		f.pos.y -= 40.0 * delta
		f.life -= delta
		if f.life > 0.0:
			live.append(f)
	floaters = live

func _end_run(won: bool) -> void:
	if _preview:
		_start_stage()   # the Try window never ends: the stage starts over
		return
	if stage_cleared or game_over:   # it already ran: a loss in the very frame of the win ran it twice (coins and season XP paid twice, the loss card over the win)
		return
	_save_batch = true   # every save change below goes into one write (_end_flush)
	_save_pending = {}
	if _auto_hint:   # the first fight with AUTO open is over: its ring has had its turn
		_auto_hint = false
		_write_save({"auto_hinted": true})
	if won:
		stage_cleared = true
		Sfx.play("win")
	else:
		game_over = true
		Sfx.play("lose")
	dragging = false
	_resume_clear()   # the fight is over: nothing to pick up
	var d := _read_save()
	# pilot XP: what you destroyed, plus a bonus the first time this stage is cleared
	var was := int(d.get("stage_unlocked", 1))
	var old_xp := int(d.get("pilot_xp", 0))
	_xp_bonus = Turrets.first_clear_bonus(stage) if won and not elite and not _is_trial() and stage >= was else 0
	_first_win = won and was <= 1 and not elite and not _is_trial()   # the very first win of a save: the end card shows only what matters (first-hour audit)
	# an element trial (Promotion): the first clear of a step pays shards, coins, crystals
	_etrial_first = false
	_etrial_reward = {}
	_gift_got = ""   # (set again below on the win that gives him: a later loss in the same scene showed "SPARKS JOINS YOU" again)
	if not etrial.is_empty() and won:
		_etrial_first = Promotion.etrial_won(d, String(etrial.el), int(etrial.step))
		_etrial_reward = Promotion.etrial_reward(int(etrial.step), _etrial_first, String(etrial.el), _hero_id)
		Progress.grant(d, _etrial_reward)
		_write_save({"etrials": d.get("etrials", {}), "coins": int(d.coins), "crystals": int(d.get("crystals", 0)), "hero": d.get("hero", {}), "materials": d.get("materials", {})})   # the materials too: the step's essence was shown on the end screen but never saved
	if run_mode:   # an Expedition fight: the run takes the result (Runs.fight_done)
		_run_end(won)
	# the kills of this fight count toward the mastery of the weapon class he carried (Mastery)
	if not _kit_on:   # a borrowed kit (an anomaly week) earns no mastery and no contract marks
		Mastery.add_kills(d, _mastery_cls, kills)
		_write_save({"mastery": d.get("mastery", {})})
	# the hero on duty adds to his contracts (Contracts): a win, his kills, his abilities
	if Contracts.open(d) and not _kit_on:
		Contracts.add(d, _hero_id, won, kills, _abilities_used)
		_write_save({"contracts": d.contracts})
	# HERO QUESTS (hero_quests.gd): the hero on duty's ladder tallies, once a fight (every mode; not a borrowed kit)
	if not _kit_on and not _hq_counted:
		_hq_counted = true
		var hq_max := 0
		var hq_evo := 0
		for cid in card_levels:
			if Cards.FUSIONS.has(cid):
				hq_evo += 1
			elif Cards.overcharged(card_levels, String(cid)):
				hq_max += 1
		HeroQuests.add(d, _hero_id, {"kills": kills, "won": won, "ability": _abilities_used, "boss": _hq_boss,
			"maxed": hq_max, "evolve": hq_evo, "held": hull >= hull_max * 0.5, "mine": _hq_n})
		_write_save({"hero_q": d.get("hero_q", {})})
	var tw_abil := _abilities_used   # (the Trophy Wall reads it with the run: TrophyWall.note_run)
	_abilities_used = 0
	# season XP for every fight (Season): more for a win, a little on top for the special modes
	_season_xp = 0
	_season_up = false
	if Season.open(d):
		_season_xp = (Season.XP_WIN if won else Season.XP_LOSS) + (Season.XP_SPECIAL if _is_trial() else 0)
		var tier_was := Season.tier(d)
		Season.add_xp(d, _season_xp)
		_season_up = Season.tier(d) > tier_was
		_write_save({"season": d.season})
	# a weekly event fight: event points, win or lose (Events.points_for)
	_event_points = 0
	if event_run:
		_event_points = Events.points_for(won, hull / maxf(hull_max, 1.0), _hp_share())
		Events.add_points(d, _event_points)
		_write_save({"event": d.event, "event_tokens": int(d.get("event_tokens", 0))})   # the tokens too (they were never saved)
	# a Boss Rush: coins for every boss down, the first full line of each length pays more (BossRush.finish)
	_rush = {}
	if boss_rush:
		_rush = BossRush.finish(d, wave_index, time_alive, _fz_from)   # (it only ever ends by falling: the rounds cleared are the score)
		_write_save({"bossrush": d.bossrush, "coins": int(d.coins), "crystals": int(d.get("crystals", 0)), "materials": d.get("materials", {})})
	# the daily challenge: the first win of the day pays its reward
	_daily_reward = {}
	_daily_res = {}
	if daily:   # Today s Mission: three steps, each paid once a day, and the streak (Promotion.daily_finish)
		_daily_res = Promotion.daily_finish(d, won, hull / maxf(hull_max * clampf(Promotion.fx(_mods, "hull_start"), 0.05, 1.0), 1.0), _hp_share())
		_daily_reward = _daily_res.reward
		if int(_daily_res.steps) > 0:
			_write_save({"mission": d.get("mission", {}), "daily_day": int(d.get("daily_day", -1)), "crystals": int(d.get("crystals", 0)), "materials": d.get("materials", {})})
	# a stage bounty: a win under the restriction pays its reward, once (Bounties.finish)
	_bounty = {}
	if bounty != "" and not won:   # a LOST bounty gives its power tokens back (Rudy 2026-11-18): trying a hard one costs nothing
		coins_earned = 0   # and it pays nothing, so losing on purpose is not a free coin farm (economy audit)
		_coins_f = 0.0
		_parts_got = {}
		var back: int = Energy.cost(false, stage)
		if back > 0:
			Energy.update(d)
			d["energy"] = int(d.get("energy", 0)) + back
			_write_save({"energy": int(d.energy), "energy_t": d.get("energy_t", 0)})
			_bounty = {"paid": false, "reward": {}, "why": "Not this time. Your %d %s is back." % [back, Energy.WORD.to_lower()]}
	if bounty != "" and won:
		_bounty = Bounties.finish(d, stage, time_alive)
		if bool(_bounty.paid):
			_write_save({"bounties": d.bounties, "crystals": int(d.get("crystals", 0)), "materials": d.get("materials", {})})
	# a promotion trial: a win the first time = the next rank, for good (Promotion)
	_promoted = false
	if promo >= 0 and won and Promotion.won(d, promo):
		_promoted = true
		_xp_bonus = Promotion.XP_BONUS
		_write_save({"promotion": int(d.promotion)})
	_xp_gain = int(score / 50 * _pilot_xp_mult) + _xp_bonus
	_level_before = Turrets.pilot_level(old_xp)
	_level_after = Turrets.pilot_level(old_xp + _xp_gain)
	if horde:   # the wave count is the score; a new best is saved (on the one Horde scale: Horde.record, LONGEVITY-MAP.md item 5)
		_horde_best = maxi(_horde_best, Horde.best(d))   # the best in the save counts: after Retry a shorter run used to overwrite it (and said NEW BEST)
		_horde_new_best = Horde.record(d, wave_index + 1, score, _fz_from)   # (the all-time best_horde counts the waves fought)
		_horde_pay = Horde.finish(d, wave_index, kills, _fz_from)   # the milestones reached for the first time (waves CLEARED; none when it cleared no wave of its own)
		_write_save({"horde": d.horde, "best_horde": int(d.best_horde), "best_horde_score": int(d.best_horde_score), "crystals": int(d.get("crystals", 0)), "materials": d.get("materials", {})})   # (a late milestone's Hero Core and Recruit Beacon are materials)
	# THE BOSS TROPHY: the first Standard clear of a planet boss stage pays once, on top of everything (boss_trophy_take)
	_boss_trophy = boss_trophy_take(d, stage) if won and not elite and not horde and not _is_trial() and (StageData.boss_kind(stage) == "boss" or stage >= was) else {}   # (a mini-boss pays its beacons on its true first clear only: an old save replaying one gets none)
	if won and elite and not horde and not _is_trial() and stage >= int(d.get("elite_unlocked", 1)):   # an Elite boss stage's first clear: its Recruit Beacon (Beacons.elite_first)
		_boss_trophy = Beacons.elite_first(stage)
		if not _boss_trophy.is_empty():
			Progress.grant(d, _boss_trophy)
	var patch := {"coins": int(d.get("coins", 0)) + coins_earned, "best_score": maxi(score, int(d.get("best_score", 0))),
		"best_kills": maxi(kills, int(d.get("best_kills", 0))), "pilot_xp": old_xp + _xp_gain}
	if not _boss_trophy.is_empty():   # (its coins and parts are already in d: the lines above and below carry them)
		if d.has("boss_trophies"):
			patch["boss_trophies"] = d.boss_trophies
		if d.has("beacon"):   # (the stage-20 guarantee)
			patch["beacon"] = d.beacon
		patch["crystals"] = int(d.get("crystals", 0))
		patch["materials"] = Materials.read(d)
	_heat_end(d, won, patch)   # HEAT: a step cleared the first time pays once
	# stars for the stage map = the 3 stage objectives (_objectives): cleared, base hull
	# above half, the pilot untouched (dev172: HP instead of hearts; a hit is a hit)
	if won and not elite and not _is_trial():
		var got := 1 + (1 if hull >= hull_max * 0.5 else 0) + (1 if Promotion.untouched(_hp_share()) else 0)
		var st = d.get("stars", {})
		if typeof(st) != TYPE_DICTIONARY:
			st = {}
		st[str(stage)] = maxi(int(st.get(str(stage), 0)), got)
		patch["stars"] = st
		_stars_got = got
	# stage clear: 2 Alloy (+1 per 10 stages), a Plasma Cell on every 5th stage, all kept
	# with what was picked up (parts are kept even when the base falls)
	if won:
		_parts_got["alloy"] = int(_parts_got.get("alloy", 0)) + 2 + stage / 10 + (2 if _base_perks.has("refinery") else 0)   # Refinery Lv.5
		if stage % 5 == 0:
			_parts_got["cell"] = int(_parts_got.get("cell", 0)) + 1
	_heat_parts()   # HEAT: parts x its pay
	var owned := Parts.read(d)
	for k in _parts_got:
		owned[k] = int(owned.get(k, 0)) + int(_parts_got[k])
	var parts_only := {}
	for k in Parts.ORDER:   # Parts.read carries the materials too (dev189); only the parts go in "parts"
		parts_only[k] = int(owned.get(k, 0))
	patch["parts"] = parts_only
	# materials (materials.gd, dev189): a boss stage or an Elite win pays this planet's essence,
	# later stages trickle barrels and rotors, Horde pays a barrel and a rotor per 10 waves
	_mats_got = {}
	if won and not _is_trial():
		_mats_got = Materials.horde_drop(wave_index + 1) if horde else Materials.stage_drop(stage, elite, rng, (stage >= was) if not elite else stage >= int(d.get("elite_unlocked", 1)), Heroes.element_of(_hero_id))   # (an Elite boss stage: the Epic Keycard on its first clear only; one essence of the hero on duty)
	elif horde and not won:
		_mats_got = Materials.horde_drop(wave_index - _fz_from)   # (the waves this run fought: it may start further up, Horde.start_wave)
	if horde:   # Horde Keycards come from its milestones, the first time (Horde.mile_reward), like Boss Rush; a key every run was a farm (REVIEW-economy-2.md)
		_mats_got.erase("key_u")
	if not _mats_got.is_empty():
		var md := {"materials": Materials.read(d)}
		for k in _mats_got:
			md.materials[k] = int(md.materials[k]) + int(_mats_got[k])
		patch["materials"] = md.materials
	# salvage (was a weapon copy, dev139; weapon copies are gone, Arsenal): always on boss stages and
	# in Elite, else about a third of the time, a pile of coins by the rarity that dropped
	_gear_got = {}
	if won and rng.randf() < GearData.drop_chance(stage, elite):
		_gear_got = GearData.roll_drop(stage, rng)
		_gear_got["coins"] = StageData.salvage_coins(String(_gear_got.rarity), stage)   # through the income dial (2026-12-02, REVIEW-economy-2.md)
		patch["coins"] = int(patch.coins) + int(_gear_got.coins)
	# hero shards (heroes, dev172): a boss stage or an Elite win drops shards of the hero this
	# planet is weak to (Heroes.hero_for_planet), so stars come from playing where he shines
	_shards_got = {}
	_shards_spot = {}
	if won and not _is_trial() and (StageData.boss_kind(stage) != "" or elite):
		var hh := Heroes.read(d)
		var hid := Heroes.hero_for_planet_owned(hh, stage, _hero_id)   # the hero on duty when the planet is weak to HIS element, else one of it the player OWNS, else the hero on duty (never a hero he does not have)
		var sn := (3 if StageData.boss_kind(stage) == "boss" else 2) + (1 if elite else 0)
		Heroes.add_shards(hh, hid, sn)
		patch["hero"] = Heroes.write(hh)
		_shards_got = {"id": hid, "n": sn}
	# THE WEEKLY SPOTLIGHT (Spotlight, LONGEVITY-MAP.md 4c): the week's hero, flown and winning, earns shards of his own
	if won and not _is_trial() and Spotlight.on(d, _hero_id):
		var sp_h := Heroes.read({"hero": patch["hero"]} if patch.has("hero") else d)
		var sp_boss: int = int(_shards_got.get("n", 0)) if String(_shards_got.get("id", "")) == _hero_id else 0
		var sp_n := Spotlight.extra_shards(sp_boss)
		Heroes.add_shards(sp_h, _hero_id, sp_n)
		patch["hero"] = Heroes.write(sp_h)
		if _shards_got.is_empty() or String(_shards_got.get("id", "")) == _hero_id:
			_shards_got = {"id": _hero_id, "n": sp_boss + sp_n}   # (the end screen shows them with the loot)
		else:
			_shards_spot = {"id": _hero_id, "n": sp_n}   # the boss shards went to another hero: his own tile beside them (review fix 2026-12-04)
	if won and not _is_trial() and elite:   # Elite is its own ladder (dev167): a win opens the next Elite stage
		patch["elite_unlocked"] = maxi(stage + 1, int(d.get("elite_unlocked", 1)))
	if won and not _is_trial() and not elite:   # a trial never unlocks stages; Elite has its own ladder
		patch["stage_unlocked"] = maxi(stage + 1, was)
		stage_unlocked = patch["stage_unlocked"]
		if stage + 1 > was and stage + 1 <= StageData.MAX_STAGE:   # a first clear: Home moves on to the new stage (it kept offering the one just beaten)
			patch["selected_stage"] = stage + 1
			patch["stage_std"] = stage + 1   # Home's own Standard pick moves on too (hub.gd _stage_of)
		# THE FIRST BOSS GIVES THE SECOND HERO (Heroes.boss_gift): his at once, so "Next stage" can already
		# be flown with him; the end screen shows his face among the loot and Home gives him his moment
		var gd := {"stage_unlocked": int(patch["stage_unlocked"]), "boss_gift": int(d.get("boss_gift", 0))}
		if patch.has("hero") or d.has("hero"):
			gd["hero"] = patch.get("hero", d.get("hero", {}))
		_gift_got = Heroes.GIFT_HERO if Heroes.boss_gift(gd) else ""
		if int(gd.boss_gift) != int(d.get("boss_gift", 0)):
			patch["boss_gift"] = int(gd.boss_gift)
			if gd.has("hero"):
				patch["hero"] = gd.hero
	# (e1) A PILOT LEVEL UP TOPS UP THE FUEL (Rudy 7 Dec, SETTLED-2026-12-07.md FIRST-HOUR FIXES): +Energy.LEVEL_FUEL a level
	# gained, up to capacity + 30 since 8 Dec (Energy.level_gain; Fuel above that is kept), once Fuel is in use (before
	# stage 5 nothing costs it). The end card says what was really paid (nothing when at the cap).
	# Home flies it to the counter (save "fuel_fly", hub.gd _fly_fuel). A loss refunds nothing.
	_fuel_got = 0
	if _level_after > _level_before and not _preview and Energy.in_use(d):
		var fe := {"energy": d.get("energy", Energy.MAX), "energy_t": d.get("energy_t", Time.get_unix_time_from_system()), "fuel_fly": d.get("fuel_fly", 0)}
		_fuel_got = Energy.level_gain(fe, _level_after - _level_before)
		for fk in fe:
			patch[fk] = fe[fk]
	if won and not _is_trial() and not elite:   # the goal line after a loss names what helps most (Goals.next): a win clears it
		patch["last_lost"] = 0
	elif not won and not _is_trial() and not elite and not horde and not boss_rush:
		patch["last_lost"] = stage
	_write_save(patch)
	var ncards := 0
	for k in card_levels:
		ncards += int(card_levels[k])
	_end_flush({"kills": kills, "kills_by_type": _kills_by, "won": won, "stage": stage,
		"boss": StageData.boss_kind(stage) if won else "", "perfect": won and _stars_got == 3, "gems": _gems_got,
		"cards": ncards, "seconds": time_alive, "coins": coins_earned, "mode": horde or elite or _is_trial(),
		"tw": {"hero": _hero_id, "kit": _kit_on, "abil": tw_abil, "hp": pilot_hp / maxf(pilot_hp_max, 1.0), "hull": hull / maxf(hull_max, 1.0), "cards": card_levels.keys()}})   # (for the Trophy Wall only)
	_show_end(won)

# the end of the fight's one write: the save as on disk, every change _end_run made laid over it in order,
# then the run's stats (what Progress.record_run did with its own read and write)
func _end_flush(run: Dictionary) -> void:
	_save_batch = false
	var full := _read_save()
	for k in _save_pending:
		full[k] = _save_pending[k]
	_save_pending = {}
	Progress.record_run_in(full, run)
	SaveIO.write(full)

# ------------------------------------------------------------------ UI

func _build_ui() -> void:
	# pause button: invisible hit area over the frame drawn in _draw_hud (a bit bigger, for thumbs)
	_pause_btn = Button.new()
	_pause_btn.flat = true
	_pause_btn.focus_mode = Control.FOCUS_NONE
	_pause_btn.position = PAUSE_RECT.position - Vector2(6, 6)
	_pause_btn.size = PAUSE_RECT.size + Vector2(12, 12)
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		_pause_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_pause_btn.pressed.connect(_toggle_pause)
	add_child(_pause_btn)
	for spec in [[SPEED_RECT, _cycle_speed], [CARDS_RECT, _toggle_cards]]:
		var hb := Button.new()
		hb.flat = true
		hb.focus_mode = Control.FOCUS_NONE
		hb.position = Rect2(spec[0]).position - Vector2(3, 6)
		hb.size = Rect2(spec[0]).size + Vector2(6, 12)
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			hb.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		hb.pressed.connect(spec[1])
		add_child(hb)
		if Rect2(spec[0]) == SPEED_RECT:
			_speed_btn = hb
	# (the hero ability's own button bottom left stood here: since the CORE TAP merge, 2026-12-04, a tap on the core fires it)
	_auto_btn = Button.new()   # AUTO / MANUAL (drawn in _draw_auto_btn, which also keeps it in place)
	_auto_btn.flat = true
	_auto_btn.focus_mode = Control.FOCUS_NONE
	_auto_btn.size = Vector2(58, 58)
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		_auto_btn.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_auto_btn.pressed.connect(_toggle_auto)
	add_child(_auto_btn)
	_cards_view = Control.new()
	_cards_view.visible = false
	add_child(_cards_view)
	# pause menu (filled by _fill_pause each time it opens)
	_pause_panel = Control.new()
	_pause_panel.visible = false
	add_child(_pause_panel)
	# card pick panel (filled when opened)
	_card_panel = Control.new()
	_card_panel.visible = false
	add_child(_card_panel)
	# end panel (filled when shown)
	_end_panel = Control.new()
	_end_panel.visible = false
	add_child(_end_panel)

# The 3 star objectives of every stage. state: "todo" (not decided yet), "ok" (on track),
# "done", "fail". Shown at the start, in the pause menu and on the Stage Cleared screen.
func _objectives(won: bool = false) -> Array:
	var hull_ok := hull >= hull_max * 0.5 * (clampf(Promotion.fx(_mods, "hull_start"), 0.05, 1.0) if daily else 1.0)   # (Today s Mission: half of the hull he STARTED with)
	if daily:   # the mission s three steps stand in for the stars
		return [{"text": Promotion.daily_step(0), "state": "done" if won else "todo"}, {"text": Promotion.daily_step(1), "state": ("done" if won else "ok") if hull_ok else "fail"}, {"text": Promotion.daily_step(2), "state": ("done" if won else "ok") if hull_ok and Promotion.untouched(_hp_share()) else "fail"}]
	return [
		{"text": "Clear the stage", "state": "done" if won else "todo"},
		{"text": "Keep the base hull above half", "state": ("done" if won else "ok") if hull_ok else "fail"},
		{"text": Promotion.untouched_text(), "state": ("done" if won else "ok") if Promotion.untouched(_hp_share()) else "fail"},   # (was "Take no damage": LONGEVITY-MAP.md item 3b)
	]

# damage by source (dev199, from Rudy's Rogue Defense note): "hero", "drone" or a turret type;
# counted as what the bug actually lost, like the share stats
func _count_dmg(src: String, dmg: float, e: Dictionary) -> void:
	_dmg_by[src] = float(_dmg_by.get(src, 0.0)) + minf(dmg, maxf(float(e.hp), 0.0))

# the DAMAGE block for the pause menu and the clear screen: every source with its share
# and total, biggest first, a thin bar each; compact = fewer rows, smaller
# how many sources did damage this fight (one = the hero alone: the DAMAGE block says nothing then)
func _dmg_sources() -> int:
	var n := 0
	for k in _dmg_by:
		if float(_dmg_by[k]) > 0.0:
			n += 1
	return n

func _dmg_rows(compact: bool = false) -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	var total := 0.0
	for k in _dmg_by:
		total += float(_dmg_by[k])
	var keys: Array = _dmg_by.keys()
	keys.sort_custom(func(a, b): return float(_dmg_by[a]) > float(_dmg_by[b]))
	box.add_child(UIKit.label("DAMAGE  ·  %s total" % _short(int(total)), 10 if compact else 11, UIKit.MUTED))
	if total <= 0.0:
		box.add_child(UIKit.label("nothing hit yet", 10, UIKit.MUTED))
		return box
	var elapsed: float = maxf(time_alive, 1.0)
	for k in keys.slice(0, 5 if compact else 8):
		var d: float = float(_dmg_by[k])
		var name := "Drone" if k == "drone" else (String(Heroes.ROSTER.get(_hero_id, {}).get("name", "Hero")) if k == "hero" else (String(Cards.FUSIONS[k].name) if Cards.FUSIONS.has(k) else String(k).capitalize()))   # an evolution: under its own name
		var col: Color = Heroes.element_color(Heroes.element_of(_hero_id)) if k == "hero" else (Color(0.8, 0.6, 1.0) if k == "drone" else UIKit.SOFT)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var nl := UIKit.label(name, 11 if not compact else 10, Color.WHITE)
		nl.custom_minimum_size = Vector2(96, 0)
		row.add_child(nl)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.min_value = 0.0
		bar.max_value = 1.0
		bar.value = d / total
		bar.custom_minimum_size = Vector2(0, 8)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.add_theme_stylebox_override("background", UIKit.box(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 4, 0))
		bar.add_theme_stylebox_override("fill", UIKit.box(Color(col, 0.85), Color(0, 0, 0, 0), 4, 0))
		row.add_child(bar)
		var sl := UIKit.label(("%d%%  ·  %s" % [roundi(100.0 * d / total), _short(int(d))]) if compact else ("%d%%  ·  %s  ·  %s/s" % [roundi(100.0 * d / total), _short(int(d)), _short(int(d / elapsed))]), 10, UIKit.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)   # the end card: share and total only, every bar the same length
		sl.custom_minimum_size = Vector2(96 if compact else 150, 0)
		row.add_child(sl)
		box.add_child(row)
	return box

# one loot tile on the end screen: the item's picture big, its amount under it
# everything this fight paid besides coins and XP (parts, materials, shards) as one reward (the end card's pod, _loot_pod)
func _loot_reward() -> Dictionary:
	var r := {}
	for k in Parts.ORDER:
		if int(_parts_got.get(k, 0)) > 0:
			r[String(k)] = int(_parts_got[k])
	var mats := {}
	for mk in _mats_got:
		if int(_mats_got[mk]) > 0:
			mats[String(mk)] = int(_mats_got[mk])
	if not mats.is_empty():
		r["materials"] = mats
	var sh := {}
	for sg in [_shards_got, _shards_spot]:
		if not Dictionary(sg).is_empty() and Heroes.ROSTER.has(String(sg.id)):
			sh[String(sg.id)] = int(sh.get(String(sg.id), 0)) + int(sg.n)
	if not sh.is_empty():
		r["shards"] = sh
	return r

# THE LOOT POD (FIRST-HOUR FIXES (f)): one tile beside coins and XP, the pod of the best thing inside (Rewards.token_tier)
# and the total count; a tap opens the list, every item as the house reward tile with its name
func _loot_pod(r: Dictionary, n: int) -> Control:
	var list := Rewards.items(r)
	var tile := UIKit.panel(12)
	tile.name = "LootPod"
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tv := HBoxContainer.new()
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 4)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pod_tex := UIKit.ic("chest2_%s_closed" % Rewards.token_tier(list), "ic_pack")
	var tic := TextureRect.new()
	tic.texture = pod_tex
	tic.custom_minimum_size = Vector2(26, 26)
	tic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(tic)
	var tnum := UIKit.label("x%d" % n, 16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	tnum.add_theme_font_override("font", title_font)
	tv.add_child(tnum)
	tile.add_child(_padded(tv, 4, 0, 4))
	tile.custom_minimum_size.y = maxf(tile.custom_minimum_size.y, 44.0)   # (a finger's 44 px)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			_loot_sheet(r, pod_tex))
	return tile

# THE END CARD'S SHEET HOST (review of the first-hour fixes): _end_panel is a Control of no size under the fight's
# Node2D, so a sheet opened on it (UIKit.sheet: full-rect anchors) had no room and sat as a sliver in the top corner. A
# sheet over the end card (the loot list, "not enough Fuel") opens on this screen-sized layer on top of the card; the
# phone's Back closes it (AppGuard._back_in_fight)
func _end_sheet_host() -> Control:
	var h := _end_panel.get_node_or_null("SheetHost") as Control
	if h == null or h.is_queued_for_deletion():
		h = Control.new()
		h.name = "SheetHost"
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_end_panel.add_child(h)
	_end_panel.move_child(h, -1)
	h.position = Vector2(0, -_safe_top)
	h.size = get_viewport_rect().size
	return h

func _loot_sheet(r: Dictionary, pod_tex: Texture2D) -> void:
	if not _end_panel.visible:
		return
	Sfx.play("tap")
	var sh := UIKit.sheet(_end_sheet_host(), {"title": "Loot", "pic": pod_tex, "pic_px": 64, "close": "OK"})
	(sh.layer as Control).name = "LootSheet"
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	var sv := _read_save()
	for it in Rewards.items(r):
		flow.add_child(Rewards.tile(it, Vector2(92, 108), sv))
	(sh.body as VBoxContainer).add_child(flow)

func _loot_tile(tex: Texture2D, text: String, col: Color, tip: String = "") -> Control:
	var p := PanelContainer.new()
	var sb := UIKit.box(Color(col.r * 0.14, col.g * 0.14, col.b * 0.2, 0.85), Color(col, 0.55), 10, 1)
	sb.set_content_margin_all(4)
	p.add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 0)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.custom_minimum_size = Vector2(44, 40)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vb.add_child(tr)
	vb.add_child(UIKit.label(text, 12, col, HORIZONTAL_ALIGNMENT_CENTER))
	p.add_child(vb)
	_tip_on(p, tip)
	return p

# WHAT IS THIS? (Rudy 2026-12-02: "+6, +150, +2: some people might not know what those are"): a tap on a reward
# tile shows its NAME in a small bubble above it (just the name, no "what it buys"), gone after 1.6 s or at the
# next tap. Only on a tap: the end screen stays as clean as it was.
var _tip_node: Control = null
func _tip_on(c: Control, tip: String) -> void:
	if tip == "":
		return
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and not ev.pressed:
			_show_tip(c, tip))

func _show_tip(c: Control, tip: String) -> void:
	if _tip_node != null and is_instance_valid(_tip_node):
		_tip_node.queue_free()
	var bub := PanelContainer.new()
	var sb := UIKit.box(Color(0.04, 0.07, 0.13, 0.96), Color(1, 1, 1, 0.22), 9.0, 1)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 5
	bub.add_theme_stylebox_override("panel", sb)
	bub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bub.top_level = true   # above the rows, not laid out by them
	bub.z_index = 50
	var l := UIKit.label(tip, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_font_override("font", title_font)
	bub.add_child(l)
	c.add_child(bub)
	_tip_node = bub
	var w: float = bub.get_combined_minimum_size().x
	var r := c.get_global_rect()
	bub.global_position = Vector2(clampf(r.get_center().x - w * 0.5, 6.0, get_viewport_rect().size.x - w - 6.0), r.position.y - 32.0)
	bub.modulate.a = 0.0
	var tw := bub.create_tween()
	tw.tween_property(bub, "modulate:a", 1.0, 0.12)
	tw.tween_interval(1.6)
	tw.tween_property(bub, "modulate:a", 0.0, 0.2)
	tw.tween_callback(bub.queue_free)

# a little air between a floating panel's edge and what is in it (the titles sat against the top edge)
func _padded(inner: Control, top: int = 8, side: int = 6, bottom: int = 6) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_bottom", bottom)
	m.add_theme_constant_override("margin_left", side)
	m.add_theme_constant_override("margin_right", side)
	m.add_child(inner)
	return m

# a dark wash over the whole screen that fades away by itself: a closed pick or a new stage comes
# back smoothly instead of snapping (it takes no taps)
func _undim(from: float = 0.64, secs: float = 0.16) -> void:
	if _preview or _replaying:
		return
	var c := ColorRect.new()
	c.color = Color(0.0, 0.01, 0.04, from)
	c.position = Vector2(0, -_safe_top)
	c.size = get_viewport_rect().size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	var tw := c.create_tween()
	tw.tween_property(c, "modulate:a", 0.0, secs)
	tw.tween_callback(c.queue_free)

# a five-pointed star outline
func _star_pts(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		pts.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
	return pts

# At the start of a stage: a glass card with its three star objectives, for 4 s.
func _draw_objectives_banner() -> void:
	var t := time_alive
	if t > 4.6 or stage_cleared or game_over or horde or boss_rush:   # (an endless mode has no stars to earn)
		return
	if _move_tip > 0.0:   # the very first fight: only the DRAG TO FLY tip (three boxes stood on screen in its first four seconds); the stars are on the pause menu and the win screen
		return
	var a: float = smoothstep(0.2, 0.6, t) * (1.0 - smoothstep(4.0, 4.6, t))
	if a <= 0.01:
		return
	var r := Rect2(FIELD_W * 0.5 - 160, FIELD_H * 0.3, 320, 104)
	Glass.panel(_hc, Glass.box(r, 14.0), a, Color(0, 0, 0, 0), Color(0.03, 0.05, 0.12, 0.8))
	_hc.draw_string(title_font, r.position + Vector2(0, 24), ("TODAY'S MISSION  ·  3 STEPS" if daily else "STAGE %d  ·  EARN 3 STARS" % stage), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, Color(Glass.GOLD, a))
	var objs := _objectives()
	for i in objs.size():
		var y: float = r.position.y + 46.0 + i * 20.0
		var st := _star_pts(Vector2(r.position.x + 30, y - 4), 6.5)
		_hc.draw_colored_polygon(st, Color(Glass.GOLD, 0.85 * a))
		_hc.draw_string(hud_font, Vector2(r.position.x + 46, y + 1), String(objs[i].text), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, a))

# The pause menu, rebuilt every time it opens so it shows the run as it is now: the
# stage, the wave, the star objectives so far, the cards you have, sound toggles
# (placeholders until there is sound), then Resume and Back to Hub, the same width.
func _fill_pause() -> void:
	for c in _pause_panel.get_children():
		c.queue_free()
	var vp := get_viewport_rect().size
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.6)
	dim.position = Vector2(0, -_safe_top)
	dim.size = vp
	_pause_panel.add_child(dim)
	var box := UIKit.panel(18)
	var w := 340.0
	box.custom_minimum_size = Vector2(w, 0)
	box.position = Vector2(FIELD_W * 0.5 - w * 0.5, HUD_H + 26)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	box.add_child(_padded(v))
	var title := UIKit.label("PAUSED", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", title_font)
	v.add_child(title)
	v.add_child(UIKit.label(("RANK TRIAL  ·  %s" % String(Promotion.RANKS[promo].name).to_upper()) if promo >= 0 else (Runs.exp_title(int(_run.get("exp", 1))).to_upper() if run_mode else ("STAGE %d  ·  %s" % [stage, StageData.stage_name(stage).to_upper()])), 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
	if _twist:
		v.add_child(UIKit.label("TODAY'S TWIST  ·  coins +%d%%" % roundi((Promotion.TWIST_COINS - 1.0) * 100.0), 11, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	for m in _mods:   # the trial twists, one per line with Luna's icon (dev189)
		v.add_child(Promotion.mods_row([m], 11, 20.0, true, true))
	var crow := HBoxContainer.new()   # where the fight stands, as two chips: the wave and the clock
	crow.alignment = BoxContainer.ALIGNMENT_CENTER
	crow.add_theme_constant_override("separation", 8)
	if run_mode:
		crow.add_child(UIKit.chip("Stage %d / %d" % [Runs.stage_i(_run) + 1, int(_run.get("stages", 1))], UIKit.GOLD))
	crow.add_child(UIKit.chip("Wave %d / %d" % [mini(wave_index + 1, waves.size()), waves.size()]))
	crow.add_child(UIKit.chip("%02d:%02d" % [int(time_alive) / 60, int(time_alive) % 60], UIKit.SOFT))
	v.add_child(crow)
	# objectives
	for o in _objectives():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var st: String = o.state
		var mark := UIKit.label({"todo": "...", "ok": "on track", "done": "done", "fail": "missed"}[st], 11,
			{"todo": UIKit.MUTED, "ok": UIKit.CYAN, "done": Color(0.5, 1.0, 0.55), "fail": Color(1.0, 0.45, 0.45)}[st], HORIZONTAL_ALIGNMENT_RIGHT)
		var star := UIKit.label("★", 15, UIKit.GOLD if st != "fail" else Color(0.4, 0.4, 0.5))
		row.add_child(star)
		var tl := UIKit.label(String(o.text), 13, Color.WHITE)
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tl)
		if st == "fail":   # the star itself says how it stands; only a missed one is spelled out
			row.add_child(mark)
		v.add_child(row)
	# (YOUR CARDS left the pause menu in dev167: the HUD has the cards button)
	# sound and music (placeholders, saved for when sound arrives)
	var d := _read_save()
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	for spec in [["sound_on", "Sound"], ["music_on", "Music"]]:
		var key: String = spec[0]
		var on := bool(d.get(key, true))
		var b := UIKit.ghost_button("%s: %s" % [spec[1], "On" if on else "Off"], 13)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			var now := not bool(_read_save().get(key, true))
			_write_save({key: now})
			if key == "sound_on":
				Sfx.set_on(now)
			elif key == "music_on":   # (it only saved the switch: the music played on until the next screen)
				Music.set_on(now)
				if now and not _preview:
					Music.play("battle")
			b.text = "%s: %s" % [spec[1], "On" if now else "Off"])
		srow.add_child(b)
	v.add_child(srow)
	var resume := UIKit.gold_button("Resume", 17)
	resume.custom_minimum_size = Vector2(0, 46)
	resume.pressed.connect(_toggle_pause)
	v.add_child(resume)
	var quit_b := UIKit.ghost_button(_leave_word(), 14)
	quit_b.custom_minimum_size = Vector2(0, 44)
	quit_b.pressed.connect(_confirm_leave)   # asks first (Rudy, dev209)
	v.add_child(quit_b)
	_pause_panel.add_child(box)
	box.size = Vector2(340.0, box.get_combined_minimum_size().y)
	box.position.y = maxf(HUD_H + 14.0, (FIELD_H - box.size.y) * 0.46)   # centred, a little above the middle, on any phone
	dim.modulate.a = 0.0
	dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.16)
	UIKit.pop_in(box)   # the menu pops into place (dev157)

# "Are you sure?" before leaving a stage from the pause menu: leaving restarts the stage
func _confirm_leave() -> void:
	var layer := ColorRect.new()
	layer.color = Color(0.0, 0.01, 0.04, 0.55)
	layer.position = Vector2(0, -_safe_top)
	layer.size = get_viewport_rect().size
	_pause_panel.add_child(layer)
	var p := UIKit.popup_panel()
	var w := 300.0
	p.custom_minimum_size = Vector2(w, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var costs := run_mode and Runs.LEAVE_COSTS   # an Expedition fight left on purpose costs a life (runs.gd leave_fight)
	# a Horde or Boss Rush climb has no other way to stop: leaving ENDS the run and pays it, as when the base falls
	# (night round 4: Leave went straight Home and the best wave, milestones and wave coins were all lost)
	var ends: bool = (horde or boss_rush) and not game_over and not stage_cleared
	v.add_child(UIKit.popup_title("END THE RUN?" if ends else ("LEAVE THE FIGHT?" if costs else "LEAVE THE STAGE?")))
	var msg := UIKit.label("You keep what you earned." if ends else ("It costs a life." if costs else "You will restart it from wave 1."), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(msg)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var stay := UIKit.gold_button("Stay", 15)   # the one gold button: staying is the safe answer
	stay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stay.custom_minimum_size = Vector2(0, 44)
	stay.pressed.connect(func(): UIKit.close_sheet(layer))
	row.add_child(stay)
	var go := UIKit.ghost_button("End run" if ends else "Leave", 15)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.custom_minimum_size = Vector2(0, 44)
	go.pressed.connect(func():
		if ends:
			layer.queue_free()
			paused = false
			_pause_panel.visible = false
			_end_run(false)   # the HORDE OVER / RUSH OVER card pays the run and has its own Home button
			return
		_resume_clear()   # he chose to leave: nothing to pick up
		if run_mode and not game_over and not stage_cleared:   # an Expedition fight left on purpose: a life, as a lost fight
			var d := _read_save()
			var r: Dictionary = d.get("run", _run)
			if Runs.leave_fight(r):
				_write_save({"run": r})
		# an Expedition fight goes back to its board, where the attempt lives (Rudy 7 Dec, SETTLED-2026-12-07.md)
		if run_mode:
			UIKit.go(self, "res://run_map.tscn")
		else:
			_leave_fight())   # (a mode's own page, or Home)
	row.add_child(go)
	v.add_child(row)
	p.add_child(v)
	# centred by a container: placed by hand, the card grew to the bottom of the screen (Rudy, dev271)
	var cc := CenterContainer.new()
	cc.size = layer.size
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cc)
	cc.add_child(p)
	UIKit.pop_in(p)

func _toggle_pause() -> void:
	if _brief_panel != null and is_instance_valid(_brief_panel) and not _brief_panel.is_queued_for_deletion():
		return   # the planet briefing holds the fight until Launch: Back must not unpause it behind the card (or open the menu under it)
	if _cards_open:
		_toggle_cards()
		return
	if picking or game_over or stage_cleared:
		return
	if _outro_t >= 0.0 and not paused:   # the winning flight is the fight's end: no pause (Leave from it skipped _end_run, so the won stage paid nothing; night round 2)
		return
	paused = not paused
	if paused:
		_fill_pause()
	_pause_panel.visible = paused
	# the tap on the pause button also started a drag; drop it so he does not keep firing
	dragging = false
	drag_id = -1
	queue_redraw()

func _open_cards() -> void:
	if _preview:
		return
	picking = true
	if _esc_boss >= 0 and not stat_boss.is_empty() and not bool(stat_boss.get("dead", false)):
		esc_picks += 1   # (the test player: a card pick in the middle of a boss fight)
	Sfx.play("card_open")
	dragging = false
	var frosted := false   # (a refresh: the pick's dim had the frozen blur; the new one keeps that same picture, frost.gd)
	for c in _card_panel.get_children():
		if c.has_meta("pick_dim") and c.has_meta("frost") and _card_panel.visible:
			frosted = true
		c.queue_free()
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.64)
	dim.position = Vector2(0, -_safe_top)   # up behind the camera cut-out too
	dim.size = get_viewport_rect().size
	dim.modulate.a = 0.0
	if _card_panel.visible:   # a refresh of an open pick: no second fade
		dim.modulate.a = 1.0
	else:
		dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.18)   # the fight dims, it does not blink dark
	dim.set_meta("pick_dim", true)   # (_cards_leave leaves the dim to _undim)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_card_panel.add_child(dim)
	if frosted and Frost.enabled():
		Frost.attach(dim)   # (shown over the old one going this frame: it shares the old picture, never a new one)
	var evo_pick: bool = _evo_due > 0 and _evo_any()
	var title := UIKit.label("EVOLUTION" if evo_pick else "LEVEL %d" % run_level, 20, Color(1.0, 0.82, 0.32) if evo_pick else Color(0.85, 0.75, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", title_font)
	title.position = Vector2(0, FIELD_H * 0.5 - 250)
	title.size = Vector2(FIELD_W, 30)
	_card_panel.add_child(title)
	var sub := UIKit.label("Choose one" if evo_pick else "Choose a power card", 13, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(0, FIELD_H * 0.5 - 222)
	sub.size = Vector2(FIELD_W, 20)
	_card_panel.add_child(sub)
	var picks := _offer()
	if picks.is_empty():   # every card he can be offered is at its top (a level-1 hero late in a long stage): no pick. The screen used to open with no card to tap and no way out.
		picking = false
		_card_panel.visible = false
		return
	var cw := 144.0
	var ch := 238.0
	var gap := 8.0
	# a short pick (the pool has run dry: a new player's few open cards all taken up) stands in the middle, not at the left
	var x0 := FIELD_W * 0.5 - (cw * float(picks.size()) + gap * float(picks.size() - 1)) * 0.5
	# AN EVOLUTION WITH NOTHING BESIDE IT (a new player's early fights): it said "LEVEL n · Choose a power card" over a
	# single card, with a Refresh under it that could only deal the same card again. Its own title, no Refresh.
	# (The old test, an "evolution pick" owed, never comes now: a READY evolution sits in any pick, _offer. Sweep 2026-12-02.)
	var lone: bool = picks.size() == 1 and Cards.is_evo(String(picks[0]))
	if lone:
		title.text = "YOUR FIRST EVOLUTION" if _first_evo() else "EVOLUTION"
		title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.32))
		sub.text = "Tap to take it"
	for i in picks.size():
		var id: String = picks[i]
		var card := _make_card(id, Vector2(x0 + i * (cw + gap), FIELD_H * 0.5 - 190), Vector2(cw, ch))
		card.set_meta("pick_id", id)   # (_cards_leave: the picked one flies to where it goes)
		_card_panel.add_child(card)
		# the three cards rise in one after another and settle with a small overshoot
		card.pivot_offset = Vector2(cw, ch) * 0.5
		card.scale = Vector2(0.6, 0.6)   # they POP in: small to full size with an overshoot
		card.modulate.a = 0.0
		card.position.y += 26.0
		var tw := card.create_tween().set_parallel(true)
		tw.tween_property(card, "modulate:a", 1.0, 0.18).set_delay(0.07 * i)
		tw.tween_property(card, "scale", Vector2.ONE, 0.32).set_delay(0.07 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(card, "position:y", card.position.y - 26.0, 0.32).set_delay(0.07 * i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# THE REFRESH (Rudy 2026-11-27, every mode): the free one(s), then CRYSTALS (REFRESH_CRYSTALS: more
	# each time in a fight) or, when an ad can be offered, an AD (one, then two back to back). Never
	# needed: he can always just take a card. (It was run coins, dev199.)
	var coin_cost: int = int(REFRESH_CRYSTALS[mini(_coin_refreshes, REFRESH_CRYSTALS.size() - 1)])
	var coins_now: int = int(_read_save().get("crystals", 0))
	var txt: String = ("Refresh (%d left)" % refreshes) if refreshes > 0 else ("Refresh  ·  %d crystals" % coin_cost)
	var refresh := UIKit.ghost_button(txt, 13)
	var ad_too: bool = refreshes <= 0 and Ads.ready() and bounty != "no_refresh" and not lone
	refresh.visible = not lone
	refresh.position = Vector2(FIELD_W * 0.5 - (184 if ad_too else 90), FIELD_H * 0.5 + 60)
	if ad_too:
		var ads_n: int = mini(_ad_refreshes + 1, 2)
		var adb := UIKit.ghost_button("Refresh  ·  watch %s" % ("an ad" if ads_n == 1 else "2 ads"), 13)
		adb.position = Vector2(FIELD_W * 0.5 + 4, FIELD_H * 0.5 + 60)
		adb.size = Vector2(180, 44)
		adb.pressed.connect(func():
			Ads.show(self, ads_n, func():
				_ad_refreshes += 1
				_open_cards()))
		_card_panel.add_child(adb)
	# TAKE IT TWICE (Rudy 2026-11-27: "at random sometimes: watch an ad to receive two of this upgrade"):
	# now and then one of the three carries a small gold offer over it
	if Ads.ready() and not evo_pick and (rng.randf() < DOUBLE_CHANCE or _double_force > 0):
		var can: Array = []
		for i in picks.size():
			var cid := String(picks[i])
			if Cards.CARDS.has(cid) and not Cards.is_evo(cid) and int(card_levels.get(cid, 0)) + 2 <= Cards.over_level(cid):
				can.append(i)
		if not can.is_empty():
			var di: int = can[rng.randi() % can.size()]
			var did := String(picks[di])
			var dbl := UIKit.gold_button("x2  ·  AD", 12)
			dbl.size = Vector2(96, 26)
			dbl.position = Vector2(x0 + di * (cw + gap) + cw * 0.5 - 48, FIELD_H * 0.5 - 190 - 15)
			dbl.z_index = 3
			dbl.pressed.connect(func():
				Ads.show(self, 1, func(): _pick_twice(did)))
			_card_panel.add_child(dbl)
	var hold_hint := UIKit.label("Hold it to read more" if lone else "Tap a card to take it  ·  hold to read more", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)   # (a lone card's line above already says "Tap to take it")
	hold_hint.position = Vector2(0, FIELD_H * 0.5 + 110)
	hold_hint.size = Vector2(FIELD_W, 16)
	_card_panel.add_child(hold_hint)
	refresh.size = Vector2(180, 44)
	refresh.disabled = (refreshes <= 0 and coins_now < coin_cost) or bounty == "no_refresh"
	if bounty == "no_refresh":
		refresh.text = "No refresh  ·  bounty"
	refresh.pressed.connect(func():
		if refreshes > 0:
			refreshes -= 1
			_open_cards()
		elif int(_read_save().get("crystals", 0)) >= coin_cost:
			_write_save({"crystals": int(_read_save().get("crystals", 0)) - coin_cost})
			_coin_refreshes += 1
			Sfx.play("coin")
			_open_cards())
	if _card_panel.get_child_count() > 3:
		Tips.first(get_tree(), [["cards", _card_panel.get_child(3)]])   # the first card
	_card_panel.add_child(refresh)
	# the words and buttons arrive too (motion pass 2026-12-02; they used to appear in one frame): the title and
	# its line drop 6 px into place as they fade, the buttons and the hint fade in after the third card
	if not _card_panel.visible and not Perf.lite() and DisplayServer.get_name() != "headless":
		for c in _card_panel.get_children():
			if not (c is Control) or c.is_queued_for_deletion() or c.has_meta("pick_dim") or c.has_meta("pick_id"):
				continue
			var ctl: Control = c
			ctl.modulate.a = 0.0
			var tw := ctl.create_tween().set_parallel(true)
			if ctl == title or ctl == sub:
				var y0: float = ctl.position.y
				ctl.position.y = y0 - 6.0
				tw.tween_property(ctl, "position:y", y0, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				tw.tween_property(ctl, "modulate:a", 1.0, 0.15)
			else:
				tw.tween_property(ctl, "modulate:a", 1.0, 0.18).set_delay(0.25)
	_card_panel.visible = true

# A card's picture: Luna's cards/pic_<id>.png, else a menu icon. A fusion without its
# own picture shows its two parts side by side, overlapping.
# the cards taken this run, as a row of small pictures beside the LV chip with a pip per level
# (dev199, Rudy's Undead Slayer note): the build at a glance; overcharged ones framed gold
var _card_tex_cache := {}
# ONE lookup for a card's picture, shared by the card pick (_card_pic) and the HUD row (_card_tex):
# Luna's cards/pic_<id>.png, else the "pic" its definition names (a bond or a base card = its building);
# an evolution without its own picture shows the card it grew from. "" = nothing painted: a menu icon.
static func card_pic_path(id: String) -> String:
	var own := "res://cards/pic_%s.png" % id
	if ResourceLoader.exists(own):
		return own
	if Cards.FUSIONS.has(id):
		return card_pic_path(String(Cards.FUSIONS[id].parts[0]))
	var path := String(Cards.def(id).get("pic", ""))
	return path if path != "" and ResourceLoader.exists(path) else ""

static func card_icon(id: String) -> String:   # the menu icon a card without a picture borrows
	if Cards.FUSIONS.has(id):
		return card_icon(String(Cards.FUSIONS[id].parts[0]))
	return String(Cards.def(id).get("icon", "event"))

static func card_tex_of(id: String) -> Texture2D:
	var path := card_pic_path(id)
	return load(path) if path != "" else Icons.get_icon(card_icon(id))

func _card_tex(id: String) -> Texture2D:
	if not _card_tex_cache.has(id):
		_card_tex_cache[id] = card_tex_of(id)
	return _card_tex_cache[id]

func _draw_card_row(at: Vector2) -> void:
	if card_levels.is_empty():
		return
	var ids: Array = card_levels.keys()
	var px := 18.0
	var step := px + 5.0
	var room: int = int((FIELD_W - 150.0 - at.x) / step)   # up to the HUD buttons on the right
	var shown: int = mini(ids.size(), room)
	# (performance pass 2026-11-30: the row is drawn in three sweeps, all the boxes and their edges, then all
	# the pips, then the pictures, so each sweep is one draw call where every card used to cost four. Nothing
	# in the row overlaps, so the picture is the same. The 1 px edge is four thin boxes: a line frame is a
	# shape the phone cannot batch.)
	var cols: Array = []
	for i in shown:
		var id: String = ids[i]
		var def: Dictionary = Cards.def(id)
		var over: bool = Cards.overcharged(card_levels, id)
		var col: Color = Glass.GOLD if over else Cards.COLOR.get(String(def.get("rarity", "common")), Color.WHITE)
		cols.append(col)
		var g := Rect2(at + Vector2(i * step, 0), Vector2(px, px)).grow(1.0)
		_hc.draw_rect(g, Color(0.03, 0.05, 0.12, 0.85))
		var edge := Color(col, 0.9)
		_hc.draw_rect(Rect2(g.position.x - 0.5, g.position.y - 0.5, g.size.x + 1.0, 1.0), edge)
		_hc.draw_rect(Rect2(g.position.x - 0.5, g.end.y - 0.5, g.size.x + 1.0, 1.0), edge)
		_hc.draw_rect(Rect2(g.position.x - 0.5, g.position.y + 0.5, 1.0, g.size.y - 1.0), edge)
		_hc.draw_rect(Rect2(g.end.x - 0.5, g.position.y + 0.5, 1.0, g.size.y - 1.0), edge)
	for i in shown:
		# level pips under it
		for k in mini(int(card_levels[ids[i]]), 3):
			Backdrop.dot(_hc, at + Vector2(i * step + 3.0 + k * 6.0, px + 4.0), 1.6, Color(cols[i], 0.95))
	for i in shown:
		var tex := _card_tex(String(ids[i]))
		if tex != null:
			_hc.draw_texture_rect(tex, Rect2(at + Vector2(i * step, 0), Vector2(px, px)), false)
		else:   # nothing painted and no icon: a small diamond in its colour, never an empty square
			var dc: Vector2 = at + Vector2(i * step + px * 0.5, px * 0.5)
			_hc.draw_colored_polygon(PackedVector2Array([dc + Vector2(0, -5), dc + Vector2(5, 0), dc + Vector2(0, 5), dc + Vector2(-5, 0)]), Color(cols[i], 0.9))
	if ids.size() > shown:
		_hc.draw_string(hud_font, at + Vector2(shown * step, 13.0), "+%d" % (ids.size() - shown), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UIKit.MUTED)

func _card_pic(id: String, h: float) -> Control:
	# until its own picture is painted, an evolution shows the picture of the card it grew from, alone
	# (Rudy 2026-11-18: not the two parts side by side): card_pic_path follows that, for the HUD row too
	var icon := TextureRect.new()
	var pic_path := card_pic_path(id)   # Luna's picture first; a hero card without one yet borrows its weapon art (cards.gd "pic": Rook's Twin Trigger)
	icon.texture = _card_tex(id)
	if pic_path != "":
		icon.custom_minimum_size = Vector2(0, h)
	else:
		icon.custom_minimum_size = Vector2(0, h * 0.76)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon

# THE CARD, REBUILT (Rudy 2026-11-17: the old cards never looked good; make them pop, and a tap takes
# the card at once). Mostly picture: a band in the colour of its TYPE (offence, defence, passive), the
# picture, the name, a pip per level, ONE short line. Gold when the pick is the card's top level, pink
# for an evolution. Tap = taken. HOLD a card = a panel under the three with everything about it.
func _make_card(id: String, pos: Vector2, size: Vector2) -> Control:
	var def: Dictionary = Cards.def(id)
	var fusion := Cards.is_evo(id)
	var lvl: int = int(card_levels.get(id, 0))
	var over := not fusion and Cards.overcharges(id, lvl)
	var ty := Cards.type_of(id)
	var gold := Color(1.0, 0.82, 0.32)
	var edge: Color = Cards.COLOR.fusion if fusion else (gold if over else Cards.TYPE_COLOR[ty])
	var ink := Color(0.05, 0.07, 0.13)
	var b := Button.new()
	b.position = pos
	b.size = size
	b.clip_contents = true
	# THE BOX IS A GRADIENT, not a flat colour (Rudy 2026-11-18): the card s own colour glowing at the top,
	# sinking through a deep shade of it into navy at the foot. Drawn in thin rows, pulled in at the
	# rounded corners; the button itself only keeps the coloured edge.
	b.add_theme_stylebox_override("normal", UIKit.box(Color(0, 0, 0, 0), Color(edge, 0.95), 16.0, 2))
	b.add_theme_stylebox_override("hover", UIKit.box(Color(1, 1, 1, 0.04), edge, 16.0, 2))
	b.add_theme_stylebox_override("pressed", UIKit.box(Color(1, 1, 1, 0.12), Color.WHITE, 16.0, 2))
	var grad := Control.new()
	grad.set_anchors_preset(Control.PRESET_FULL_RECT)
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grad.show_behind_parent = true
	var g_foot := Color(0.09, 0.05, 0.15) if fusion else Color(0.04, 0.065, 0.12)
	var g_stops: Array = [[0.0, (gold if fusion else edge).lerp(Color.WHITE, 0.1)], [0.2, edge.darkened(0.42)], [0.55, g_foot.lerp(edge, 0.16)], [1.0, g_foot]]
	grad.draw.connect(func():
		var w: float = grad.size.x
		var h: float = grad.size.y
		var rad := 15.0
		var row := 3.0
		var y := 1.0
		while y < h - 1.0:
			var y2: float = minf(y + row, h - 1.0)
			var cols: Array = []
			for yy in [y, y2]:
				var u: float = yy / h
				var c: Color = g_stops[-1][1]
				for k in g_stops.size() - 1:
					if u <= float(g_stops[k + 1][0]):
						c = (g_stops[k][1] as Color).lerp(g_stops[k + 1][1], (u - float(g_stops[k][0])) / (float(g_stops[k + 1][0]) - float(g_stops[k][0])))
						break
				cols.append(c)
			var ym: float = (y + y2) * 0.5
			var dy: float = maxf(rad - ym, ym - (h - rad))   # how far into a rounded corner this row sits
			var inset: float = 1.0 + (rad - sqrt(maxf(rad * rad - dy * dy, 0.0)) if dy > 0.0 else 0.0)
			grad.draw_polygon(PackedVector2Array([Vector2(inset, y), Vector2(w - inset, y), Vector2(w - inset, y2), Vector2(inset, y2)]), PackedColorArray([cols[0], cols[0], cols[1], cols[1]]))
			y = y2)
	b.add_child(grad)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# the band: what kind of card this is, readable before anything else
	var band := Panel.new()
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0, 0, 0, 0)   # the gradient is the colour now; the band only places the MAX / EVOLVE word
	bsb.corner_radius_top_left = 14
	bsb.corner_radius_top_right = 14
	band.add_theme_stylebox_override("panel", bsb)
	band.position = Vector2(2, 2)
	var worded := fusion or over   # only the special picks carry a word; a normal card s colour says its kind (Rudy 2026-11-18: no OFFENSE / DEFENSE / PASSIVE written on it)
	band.size = Vector2(size.x - 4.0, 24.0 if worded else 10.0)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(band)
	var word: String = ("BOND" if Cards.BONDS.has(id) else "EVOLVE") if fusion else ("MAX" if over else "")
	var bl := UIKit.label(word, 11, ink, HORIZONTAL_ALIGNMENT_CENTER)
	bl.add_theme_font_override("font", title_font)
	bl.position = Vector2(0, 3)
	bl.size = Vector2(size.x, 20)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bl)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 10; v.offset_right = -10; v.offset_top = 32 if worded else 20; v.offset_bottom = -10
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_theme_constant_override("separation", 5)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# the picture gives way to a long text (an evolution's four or five lines), so nothing spills out of the card
	# FLAVOUR + NUMBERS (Rudy 2026-12-02): one short line of what the card is, and under it, smaller and
	# quieter, what this pick gives with its numbers (Cards.flavour / Cards.stats)
	var fit_line: String = Cards.flavour(id)
	var st_lines: Array = Cards.stats(id, lvl, _shot_shape)
	var st_txt: String = "\n".join(PackedStringArray(st_lines.map(func(x): return String(x))))
	var fit_w: float = size.x - 20.0
	var fit_fs := 12
	var fit_rest: float = size.y - (32.0 if worded else 20.0) - 10.0 - title_font.get_multiline_string_size(String(def.name), HORIZONTAL_ALIGNMENT_CENTER, fit_w, 14).y - (16.0 if fusion else 29.0) - (5.0 if st_txt != "" else 0.0)   # (the labels add 3 px a line over the bare text height)
	var fit_h := func(fs: int) -> float:
		var th: float = hud_font.get_multiline_string_size(fit_line, HORIZONTAL_ALIGNMENT_CENTER, fit_w, fs).y
		var sh: float = 0.0
		for sl in st_lines:
			sh += hud_font.get_multiline_string_size(String(sl), HORIZONTAL_ALIGNMENT_CENTER, fit_w, maxi(fs - 1, 11)).y + 3.0
		return th + 3.0 * roundf(th / hud_font.get_height(fs)) + sh
	var fit_pic: float = fit_rest - float(fit_h.call(fit_fs))
	if fit_pic < 62.0:   # still too long: the text one size down as well
		fit_fs = 11
		fit_pic = fit_rest - float(fit_h.call(fit_fs))
	v.add_child(_card_pic(id, clampf(fit_pic, 48.0, 84.0 if worded else 96.0)))   # (a card with a word on its band starts lower: a shorter picture keeps every name on one line across the three)
	var name_l := UIKit.label(def.name, 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	name_l.add_theme_font_override("font", title_font)
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(name_l)
	if not fusion:
		# a pip per level: the ones held in the type colour, the one this pick adds in gold
		var mx: int = int(def.max)
		var pips := Control.new()
		pips.custom_minimum_size = Vector2(0, 8)
		pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tc: Color = Cards.TYPE_COLOR[ty]
		pips.draw.connect(func():
			var pw := 16.0
			var gp := 4.0
			var x0 := (pips.size.x - (pw * mx + gp * (mx - 1))) * 0.5
			for k in mx:
				var c: Color = tc if k < lvl else (gold if k == lvl else Color(1, 1, 1, 0.14))
				pips.draw_style_box(UIKit.box(c, Color(0, 0, 0, 0), 3.0, 0), Rect2(x0 + k * (pw + gp), 1.0, pw, 6.0)))
		v.add_child(pips)
	var d := UIKit.label(fit_line, 11, Color(0.86, 0.91, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.add_theme_font_size_override("font_size", fit_fs)
	v.add_child(d)
	if st_txt != "":   # the numbers: small and quiet (gold on the top pick)
		v.add_child(UIKit.stat_list(st_lines, HORIZONTAL_ALIGNMENT_CENTER, maxi(fit_fs - 1, 11), Color(gold, 0.85) if over else Color(0.62, 0.74, 0.9, 0.9)))
	b.add_child(v)
	if fusion:
		# AN EVOLUTION STANDS OUT: a soft halo round its box that swells and fades, pink into gold,
		# and a bright edge. It is drawn outside the card, so the card must not clip it.
		b.clip_contents = false
		b.add_theme_stylebox_override("normal", UIKit.box(Color(0, 0, 0, 0), gold, 16.0, 3))
		b.add_theme_stylebox_override("hover", UIKit.box(Color(1, 1, 1, 0.05), Color.WHITE, 16.0, 3))
		var halo := Control.new()
		halo.set_anchors_preset(Control.PRESET_FULL_RECT)
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		halo.show_behind_parent = true
		halo.draw.connect(func():
			for k in 7:
				var grow := 3.0 + 3.5 * k
				var hc: Color = (Cards.COLOR.fusion as Color).lerp(gold, float(k) / 6.0)
				halo.draw_style_box(UIKit.box(Color(hc, 0.16 - 0.018 * k), Color(0, 0, 0, 0), 16.0 + grow, 0), Rect2(Vector2(-grow, -grow), halo.size + Vector2(grow, grow) * 2.0)))
		b.add_child(halo)
		b.move_child(halo, 0)   # first, so the gradient covers its middle: the glow only shows round the box
		var htw := halo.create_tween().set_loops()
		htw.tween_property(halo, "modulate:a", 0.45, 0.7).set_trans(Tween.TRANS_SINE)
		htw.tween_property(halo, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	if fusion or over:
		# the special picks breathe, so the eye goes to them first
		var tw := band.create_tween().set_loops()
		tw.tween_property(band, "modulate", Color(1.35, 1.35, 1.35), 0.55).set_trans(Tween.TRANS_SINE)
		tw.tween_property(band, "modulate", Color.WHITE, 0.55).set_trans(Tween.TRANS_SINE)
	# a tap takes it; a hold (0.4 s) opens what it does instead, and letting go then takes nothing
	var st := {"down": false, "held": false}
	var wb: WeakRef = weakref(b)   # (the card is often gone before the 0.4 s timer fires: a captured node that was freed
	b.button_down.connect(func():   # logged "Lambda capture was freed" on the phone, 2026-12-02; a weak reference does not)
		st.down = true
		st.held = false
		get_tree().create_timer(0.4).timeout.connect(func():
			if st.down and wb.get_ref() != null:
				st.held = true
				_card_info(id)))
	b.button_up.connect(func(): st.down = false)
	b.pressed.connect(func():
		if not st.held:
			_pick_card(id)
			if not _card_panel.visible:   # taken and no pick owed: the fight comes back out of the dark, it does not blink
				_undim())
	# BOND HINT (Rudy 2026-11-18): this card is the pair of a building that stands on the base: its
	# symbol in the corner, and three dots that fill as the card is levelled (the bond comes at three)
	var bond_id := Cards.bond_of(id, card_levels, _fielded())
	if bond_id != "" and not fusion:
		var btex: Texture2D = _tex.get("bld_" + String(Cards.BONDS[bond_id].building))
		var hint := Control.new()
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hint.position = Vector2(size.x - 34.0, 6.0)
		hint.size = Vector2(28.0, 38.0)
		var have: int = lvl
		hint.draw.connect(func():
			hint.draw_style_box(UIKit.box(Color(0.04, 0.06, 0.12, 0.7), Color(1.0, 0.82, 0.32, 0.9), 8.0, 1), Rect2(0.0, 0.0, 28.0, 28.0))
			if btex != null:
				hint.draw_texture_rect(btex, Rect2(3.0, 3.0, 22.0, 22.0), false)
			for k in Cards.BOND_AT:
				var dc: Color = Color(1.0, 0.82, 0.32) if k < have else (Color(1.0, 1.0, 1.0, 0.95) if k == have else Color(1.0, 1.0, 1.0, 0.25))
				hint.draw_circle(Vector2(5.0 + k * 9.0, 34.0), 2.6, dc))
		b.add_child(hint)
	# PARTNER BADGE (Rudy 2026-12-02: "I'm not seeing the icon that tells you it's a partner card"): this card
	# is the partner of an evolution whose MAIN card you already hold. The main card's picture sits in the top
	# left corner in the evolution's pink, with a gold pip per level the main card still needs (none = taking
	# this card makes the evolution ready). No words: the fight screen stays clean.
	var pf := Cards.partner_for(id, card_levels, _hero_id, _hero_lv) if not fusion else ""
	if pf != "" and int(card_levels.get(id, 0)) == 0:
		var main_id := String(Cards.FUSIONS[pf].parts[0])
		var mtex: Texture2D = _card_tex(main_id)
		var need: int = maxi(Cards.evo_level(main_id) - int(card_levels.get(main_id, 0)), 0)
		var badge := Control.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.position = Vector2(6.0, 6.0)
		badge.size = Vector2(30.0, 40.0)
		var pink: Color = Cards.COLOR.fusion
		badge.draw.connect(func():
			badge.draw_style_box(UIKit.box(Color(0.10, 0.03, 0.09, 0.85), pink, 8.0, 2), Rect2(0.0, 0.0, 30.0, 30.0))
			if mtex != null:
				badge.draw_texture_rect(mtex, Rect2(3.0, 3.0, 24.0, 24.0), false)
			for k in need:
				badge.draw_circle(Vector2(6.0 + k * 8.0, 35.0), 2.6, Color(1.0, 0.82, 0.32)))
		b.add_child(badge)
		var bt := badge.create_tween().set_loops()   # a slow pulse, so it reads as "this goes with something"
		bt.tween_property(badge, "modulate:a", 0.6, 0.8).set_trans(Tween.TRANS_SINE)
		bt.tween_property(badge, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	return b

# everything about one card, under the three (a held card): what it does, where it stands, and
# what it can become
func _card_info(id: String) -> void:
	var old := _card_panel.get_node_or_null("CardInfo")
	if old:
		old.free()
	var def: Dictionary = Cards.def(id)
	var fusion := Cards.is_evo(id)
	var p := PanelContainer.new()
	p.name = "CardInfo"
	p.add_theme_stylebox_override("panel", UIKit.box(Color(0.055, 0.09, 0.16, 0.97), Color(1, 1, 1, 0.12), 14.0, 1))
	p.position = Vector2(24, FIELD_H * 0.5 + 132)
	p.custom_minimum_size = Vector2(FIELD_W - 48, 0)
	p.size = Vector2(FIELD_W - 48, 0)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := MarginContainer.new()
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 14)
	for side in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 10)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var ty := Cards.type_of(id)
	var head: String = String(def.name) + ("   ·   EVOLUTION" if fusion else "   ·   Lv.%d / %d" % [int(card_levels.get(id, 0)), int(def.max)])
	var hl := UIKit.label(head, 13, Color.WHITE)
	hl.add_theme_font_override("font", title_font)
	v.add_child(hl)
	var l := UIKit.label(Cards.flavour(id), 12, Color(0.8, 0.87, 1.0))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	v.add_child(UIKit.stat_list(Cards.stats(id, int(card_levels.get(id, 0)), _shot_shape), HORIZONTAL_ALIGNMENT_LEFT, 11))
	m.add_child(v)
	p.add_child(m)
	_card_panel.add_child(p)
	p.modulate.a = 0.0
	p.create_tween().tween_property(p, "modulate:a", 1.0, 0.15)

func _pick_card(id: String) -> void:
	_cards_leave(id)   # the pick does not cut away: the cards leave in motion while the fight resumes (motion pass)
	if not _cards_seen_k.has(id):   # (known from the fight's start: no save read on every pick, night round 6)
		var cs := _read_save()   # the collection book (Codex): a card picked for the first time ever goes in
		if Codex.note_card(cs, id):
			_write_save({"cards_seen": cs.cards_seen})
		_cards_seen_k[id] = true
	if not _replaying:
		Sfx.play("card")
	_card_tex(id)   # its HUD-row picture, loaded now: a texture first loaded while drawing shows white
	if Cards.BONDS.has(id):   # a bond: a building and its paired card
		card_levels[id] = 1
		_bond(id)
		_evo_due = maxi(_evo_due - 1, 0)
		_card_panel.visible = false
		picking = false
		_owed_pick()
		return
	if Cards.FUSIONS.has(id):
		card_levels[id] = 1
		_fuse(id)
		Sfx.play("evolve")
		_evo_due = maxi(_evo_due - 1, 0)
		_card_panel.visible = false
		picking = false
		_owed_pick()
		return
	var over := Cards.overcharges(id, int(card_levels.get(id, 0)))
	card_levels[id] = int(card_levels.get(id, 0)) + 1
	if over:
		_overcharge(id)
		if not _replaying:   # (not when a run puts its cards back at the start of a fight)
			# its own moment (dev199, Rudy's Undead Slayer note): a gold ring off the hero, a shout,
			# a beat of hit-stop and a shake, so the third pick feels like the event it is
			_fx_add("nova", soldier_pos, 130.0, 0.6, 0.0, 2.4, Color(1.0, 0.85, 0.4))
			_burst(soldier_pos, 40.0, Color(1.0, 0.85, 0.4), 18)
			pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
			hitstop = maxf(hitstop, 0.12)
			shake = maxf(shake, 0.35)
		if not _replaying:
			Sfx.play("level", 1.3)
	var lv: int = int(card_levels[id])   # the level this pick brought the card to (a five-level card s fifth pick is its overcharge)
	# FIVE LEVELS (Rudy 2026-12-02): each pick adds its step (Cards.LEVELS says it in words); the fifth is
	# a bigger step of the same thing. top = this pick is the fifth.
	var top: bool = lv >= 5
	var i5: int = clampi(lv - 1, 0, 4)
	match id:
		"point_blank": _close_cd = lv
		"far_reach": _far_cd = lv
		"rapid_pulse": fire_rate_mult *= 1.15 if top else 1.10
		"hair_trigger":   # a trade: much faster fire, a little less a shot (the top pick loses nothing)
			fire_rate_mult *= 1.25 if top else 1.16
			if not top:
				damage_mult *= 0.94
		"heavy_caliber":   # the other trade: much bigger hits, a little slower fire
			damage_mult *= 1.25 if top else 1.18
			if not top:
				fire_rate_mult *= 0.93
		"overdrive":
			_od_need = [30, 25, 25, 20, 20][i5]
			_od_len = [4.0, 4.0, 5.5, 5.5, 7.0][i5]
		"ricochet":
			_rico_n = [1, 2, 2, 3, 3][i5]
			if lv >= 3:
				_rico_keep = maxf(_rico_keep, 0.8)
			if top:
				_rico_keep = 1.0
		"shrapnel":
			_shrap_n = [4, 4, 6, 6, 8][i5]
			_shrap_dmg = [0.35, 0.5, 0.5, 0.65, 0.8][i5]
		"heavy_bolts": damage_mult *= 1.20 if top else 1.15
		"burst_fire":
			if lv == 3:
				_burst_pen = 0.28
			else:
				burst_count += 1
		"aegis":
			var hp_up: float = 40.0 if top else 30.0   # Aegis: max HP, healed now
			pilot_hp_max += hp_up
			_aegis_flash = 1.0
			if _rig_view:
				_rig_view.shield_form = 0.0   # the band closes in around him
			pilot_hp = minf(pilot_hp + hp_up, pilot_hp_max)
		"magnet":
			magnet_level += 1
			magnet_radius = _magnet_base + 40.0 * magnet_level + (20.0 if top else 0.0)   # +40 px per card (on top of the boots)
			_gem_xp_mult *= 1.15 if top else 1.1
		"reinforced_hull":
			var sh_up: float = 40.0 if top else 30.0
			var hu_up: float = 25.0 if top else 20.0
			shield_max += sh_up
			shield = minf(shield + sh_up, shield_max)
			hull_max += hu_up
			hull = minf(hull + hu_up, hull_max)
		"chain_spark":
			if lv == 3:
				_chain_every = 4
			else:
				chain_level += 1
			if top:
				_chain_mult = maxf(_chain_mult, 1.5)
		"piercing_rounds", "hollow_phase":
			if lv == 3:
				damage_mult *= 1.06
			else:
				pierce_level += 1
			if top:
				damage_mult *= 1.08
		"split_shot":
			_split_n = [1, 1, 2, 2, 2][i5] + (FLAK_SIDES if _flak else 0)   # Flak Wall keeps its own two (a later Split Shot pick used to wipe them)
			_split_every = [4, 3, 3, 2, 2][i5]
			if top:
				_split_dmg = 0.85
		"seeker":
			_seek = [1.2, 1.8, 2.4, 3.0, 3.6][i5]
			damage_mult *= 1.10 if top else 1.05   # never a dead pick: a little damage with every level
		"drone_barrage":
			if top:
				_drone_mult *= 1.6   # x5 -> x8
			else:
				_drone_mult *= float(1 + lv) / float(lv)   # +100% of the drone s own damage a level (x2, x3, x4, x5)
		"killer_instinct":
			_crit_dmg += 0.30 if top else 0.20
			_crit_rate += 0.05 if top else 0.03
		"frost_rounds": frost_level += 1
		# talent cards (Talents.CARD_AT, dev197)
		"focus_fire": damage_mult *= 1.10 if top else 1.06
		"salvage":   # +15% coins a level (+25% the top one), of what the fight pays: it used to ADD to the multiplier, worth +150% at stage 60 where the dial is 0.17 (REVIEW-economy-2.md)
			var sal_was := _salvage_bonus
			_salvage_bonus += 0.25 if top else 0.15
			_coin_mult *= (1.0 + _salvage_bonus) / (1.0 + sal_was)
		"second_wind":
			if not _wind_used:   # once a fight: a level taken after it saved him does not bring it back (it gave up to five lives)
				_second_wind = int(card_levels[id])
		"mirror_shell": _mirror = maxi(_mirror, int(card_levels[id]))   # never below what Flak Wall gave
		"shield_recharge": _shield_rate += [0.01, 0.01, 0.01, 0.005, 0.01][i5]
		"field_medic": _regen_every = [5.0, 4.0, 3.0, 2.0, 1.5][i5]
		# base cards (Cards "bcard"): one per building, taken once; what each does is in _bc_* below
		"reflective_barrier", "field_repairs", "full_magazine", "low_orbit_care", "spiked_hull", "guard_wing", "arc_tether", "target_lock", "coolant_vent":
			_bc_take(id)
		"core_overload":
			var cd_k: float = 0.8 if top else 0.85
			_pulse_cd_mult *= cd_k
			_pulse_t *= cd_k
		# hero cards (Cards "hero"): the build-up over the five picks
		"rook_twin":
			_twin_every = [4, 3, 3, 2, 2][i5]
			if lv >= 3:
				_twin_dmg = maxf(_twin_dmg, 1.4)
			if top:
				_twin_dmg = maxf(_twin_dmg, 1.8)
		"sparks_weld":
			if lv == 3:
				_weld_every = 2
			elif top:
				_weld_every = 1
			else:
				_weld_count += 1
		"frost_freeze": _freeze_level += 1
		"nyx_mark":
			_crit_rate += 0.10 if top else 0.08
			_crit_dmg += 0.40 if top else 0.15
		"ember_burn": _burn_level += 1
		"orbit_sight", "gizmo_scrap", "tundra_paw", "inkwell_stain", "mirage_wisp", "blaze_fury": _hk_card(id, lv)   # the second six
		"cinder_salvo", "tusk_brr", "prism_split", "arc_fork", "solstice_swarm", "berg_cold": _hk_card(id, lv)   # wave 1
	if not _replaying:
		pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	_card_panel.visible = false
	picking = false
	# (2026-12-02: "any three hero cards earn an evolution pick" is gone; a READY evolution now sits in the
	# middle of every pick, _offer. The count stays for old saves and the resume.)
	if Cards.is_hero_card(id):
		_hero_picks += 1

# a card taken TWICE (the ad offer on a pick): two levels of it; the first lands quietly
func _pick_twice(id: String) -> void:
	_cards_leave(id)   # the leave motion once, while the panel is still up (both picks below find it hidden)
	_replaying = true
	_pick_card(id)
	_replaying = false
	_pick_card(id)

# THE PICK LEAVES (2026-12-02 motion pass; it used to vanish in one frame). The cards move to a layer of their
# own so the panel can close (or open the next pick) at once and the fight resumes under the motion: the card
# taken shrinks and flies to where it goes (its slot in the HUD card row; an evolution flies INTO the hero),
# the others drop 20 px and fade, the title and buttons fade. The dim is _undim's. No text is added.
func _cards_leave(id: String) -> void:
	_evo_fly = false
	if _preview or _replaying or not _card_panel.visible or DisplayServer.get_name() == "headless":
		return
	var out := Control.new()
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(out)
	var evo: bool = Cards.is_evo(id)
	var to: Vector2 = soldier_pos if evo else _card_row_slot(id)
	var lite: bool = Perf.lite()
	_evo_fly = evo and not lite   # the evolve burst goes off when the card lands (below), in real time
	for c in _card_panel.get_children():
		if not (c is Control) or c.is_queued_for_deletion() or c.has_meta("pick_dim"):
			continue
		var ctl: Control = c
		_card_panel.remove_child(ctl)
		out.add_child(ctl)
		ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tw := ctl.create_tween().set_parallel(true)
		if String(ctl.get_meta("pick_id", "")) == id and not lite:
			ctl.pivot_offset = ctl.size * 0.5
			ctl.z_index = 2
			var s: float = 0.22 if evo else 0.13   # (a HUD slot is 18 px; the card 144)
			tw.tween_property(ctl, "position", to - ctl.size * 0.5, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tw.tween_property(ctl, "scale", Vector2(s, s), 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tw.tween_property(ctl, "modulate:a", 0.0, 0.08).set_delay(0.22)
			MotionFx.card_glint(ctl, 0.24)   # Luna s shine sweeps the picked card as it goes
		else:
			tw.tween_property(ctl, "position:y", ctl.position.y + 20.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_property(ctl, "modulate:a", 0.0, 0.15)
	var life := out.create_tween()
	life.tween_interval(0.32)
	life.tween_callback(func():
		if evo and not lite:   # it lands IN him: his body pops as the evolution takes
			_burst(soldier_pos, 30.0, Cards.COLOR.fusion, 12)
			_mx.evolve(0.0)   # Luna s gold burst, as the card lands in him
			if _rig_view != null:
				_rig_view.cast()
		out.queue_free())

# the HP and XP bars' shown values, a step a frame (cheap: a few floats; battery saver = drawn at the value)
func _hud_bars_step(dt: float) -> void:
	var hk: float = clampf(pilot_hp / maxf(pilot_hp_max, 1.0), 0.0, 1.0)
	var xt: float = float(run_level) + clampf(run_xp / maxf(_xp_need(), 1.0), 0.0, 1.0)
	if Perf.lite() or _hp_seen < 0.0:
		_hp_seen = hk
		_hp_lag = hk
		_xp_shown = xt
		return
	if hk < _hp_seen - 0.0001:   # a hit: the chunk holds a beat, the fill blinks white
		_hp_hold = 0.25
		_hp_flash = 1.0
	_hp_seen = hk
	_hp_flash = maxf(_hp_flash - dt * 10.0, 0.0)
	if _hp_lag <= hk:   # healed: no chunk
		_hp_lag = hk
	elif _hp_hold > 0.0:
		_hp_hold -= dt
	else:
		_hp_lag = lerpf(_hp_lag, hk, 1.0 - exp(-9.0 * dt))
		if _hp_lag - hk < 0.003:
			_hp_lag = hk
	if xt < _xp_shown or xt - _xp_shown > 2.0:   # a new fight state or a long jump: no chase
		_xp_shown = xt if xt < _xp_shown else xt - 1.0
	var was_lv: int = floori(_xp_shown)
	_xp_shown = lerpf(_xp_shown, xt, 1.0 - exp(-10.0 * dt))
	if xt - _xp_shown < 0.002:
		_xp_shown = xt
	if floori(_xp_shown) > was_lv:   # it ran through the end: a flash as it wraps
		_xp_flash = 1.0
	_xp_flash = maxf(_xp_flash - dt * 4.0, 0.0)

# where a card sits in the HUD card row (_draw_card_row at (14, HUD_H + 26), 18 px boxes 23 px apart); a card
# taken for the first time goes at the end
func _card_row_slot(id: String) -> Vector2:
	var ids: Array = card_levels.keys()
	var i: int = ids.find(id)
	if i < 0:
		i = ids.size()
	var room: int = maxi(int((FIELD_W - 150.0 - 14.0) / 23.0), 1)
	return Vector2(14.0 + float(mini(i, room - 1)) * 23.0 + 9.0, HUD_H + 26.0 + 9.0)

# the TOP (fifth) pick of a card: only its moment now (Rudy 2026-12-02: no extra trick on top; the old
# tricks moved into the evolutions, _fuse)
func _overcharge(_id: String) -> void:
	var gold := Color(1.0, 0.82, 0.32)
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	_burst(soldier_pos, 34.0, gold, 18)
	_fx_add("nova", soldier_pos, 40.0, 0.5, 0.0, 1.6, gold)

# EVOLVE (Cards.FUSIONS): an offensive card at its top level with one level of its partner becomes
# a new named form. The card itself stays; this adds the evolved power on top.
func _fuse(id: String) -> void:
	# (2026-12-02) each evolution also brings the trick its main card's old top level gave (Cards.FUSIONS text)
	match id:
		"storm_volley":
			burst_count += STORM_BURST
			_storm_rate = STORM_RATE * (STORM_TWIN_RATE if _shot_shape == "ball" else 1.0)
			fire_rate_mult *= _storm_rate
			_storm = true
			_burst_pierce = true
		"railstorm":
			_railstorm = true
			_pierce_bonus = true
		"thunder_lance":
			_thunder = true
			_chain_mult = 2.0
			pierce_level += 1   # it works through bugs a shot passes, so it brings a pierce of its own
		"flak_wall":
			_split_n += FLAK_SIDES
			_mirror = maxi(_mirror, 5)
			_flak = true
		"gem_barrage": _hunters = true
		"afterburner":
			_wake = true
			_od_pierce = true
		"prism_shot":
			_prism = true
			_rico_n = maxi(_rico_n, 2)
		"cluster_storm":
			_cluster = true
			_shrap_chain = true
			_shove = true
			_shrap_n = maxi(_shrap_n, 4)
			_shrap_dmg = maxf(_shrap_dmg, 0.35)
		"guardian_wing":
			_drone_mult *= WM_DRONE
			_shield_rate += WM_MEND
			_wingmen = true
		_:
			if id.begins_with("sig_"):   # a hero s signature: a power of his own (SIGNATURE POWERS; was a flat +25% damage, -15% taken)
				if SIGP_OLD:   # (the sim's SIM_SIG_OLD=1: the old flat signature, to compare)
					damage_mult *= 1.25
					_def = minf(_def + 0.15, 0.75)
				else:
					_sigp_start(id)
				_sig_aura = _hk if _hk != "" else Heroes.element_of(_hero_id)   # the second six: the ring does what HE does
				_sig_id = id
				match id:   # his own card's old top trick
					"sig_frost": _shatter = true
					"sig_hollow": _phase_bonus = true
					"sig_ember": _burn_spread = true
					"sig_orbit": _far_crit = true
					"sig_gizmo": _screw_dmg = 1.0
					"sig_tundra": _paw_freeze = true
					"sig_inkwell": _stain_blind = true
					"sig_mirage": _wisp_jump = true
					"sig_blaze": _fury_burn = true
					"sig_cinder": _salvo_full = true
					"sig_tusk": _brr_freeze = true
					"sig_prism": _split_pierce = true
					"sig_arc": _arc_sig = true
					"sig_solstice": _mote_jump = true
					"sig_berg": _aura_sig_x = 1.2
	if _replaying:
		return
	var pink: Color = Cards.COLOR.fusion
	_burst(soldier_pos, 46.0, pink, 26)
	_fx_add("nova", soldier_pos, 60.0, 0.6, 0.0, 2.2, pink)
	if not _evo_fly:   # no card flight (battery saver, headless, a replay): the burst at once
		_mx.evolve(0.0)
	_evo_fly = false
	shake = maxf(shake, 0.35)
	hitstop = maxf(hitstop, 0.15)   # the bigger event gets the bigger beat (an overcharge has 0.12): motion pass 2026-12-02
	_write_save({Cards.EVO_FOUND: Cards.evo_note(_read_save(), id, _hero_id)})   # EVOBOOK (9 Dec): the card book's record of evolutions taken (a record only, nothing is granted). Keep it LAST in _fuse, after the replay return: a crash-resume replay must not count twice

# The three cards of a pick; a ready fusion takes the middle slot.
# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_cards|sparks_weld,frost_freeze,nyx_mark"): a pick of these cards
var _dbg_offer: Array = []
func _dbg_cards(ids: String, held: String = "") -> void:   # held: "burst_fire=4,rapid_pulse=1" (cards already taken)
	for kv in held.split(",", false):
		card_levels[kv.get_slice("=", 0)] = int(kv.get_slice("=", 1))
	_dbg_offer = Array(ids.split(","))
	_open_cards()

# a pick the player is still owed after the one just taken: a hero evolution.
# Opens it; an evolution with nothing left to offer is dropped.
func _owed_pick() -> void:
	if _replaying:
		return
	if _evo_due > 0 and not _evo_any():
		_evo_due = 0
	if _evo_due > 0:
		if _outro_t < 0.0 and not stage_cleared:   # (the gems that fly in as the stage ends open no pick)
			_open_cards()

# the card levels the draw sees: a spent Second Wind counts as full, so its card is not dealt again (it would do nothing now)
func _draw_levels() -> Dictionary:
	if not _wind_used or not Cards.CARDS.has("second_wind"):
		return card_levels
	var lv: Dictionary = card_levels.duplicate()
	lv["second_wind"] = int(Cards.CARDS["second_wind"].max)
	return lv

func _offer() -> Array:
	if not _dbg_offer.is_empty():
		var forced := _dbg_offer
		_dbg_offer = []
		return forced
	var fielded: Array = []   # a base card (Cards "building") comes up only while its building stands
	for sid in _base_slots:
		if String(sid) != "":
			fielded.append(String(sid))
	if _drone_on:   # Drone Barrage needs a drone (Cards "building": "*drone")
		fielded.append("*drone")
	if _pulse_open():
		fielded.append("*pulse")
	# AN EVOLUTION PICK (Rudy 2026-11-18): any three hero cards earn one; the three on offer are
	# evolutions this hero has unlocked and not taken in this fight
	if _evo_due > 0:
		var evos := Cards.evos_open(_hero_id, _hero_lv, card_levels, _drone_on)
		var bonds := Cards.bonds_open(card_levels, _fielded())   # a bond that is ready is always among the three
		if evos.is_empty() and bonds.is_empty():
			_evo_due = 0
		else:
			for i in range(evos.size() - 1, 0, -1):
				var j: int = rng.randi() % (i + 1)
				var tmp = evos[i]
				evos[i] = evos[j]
				evos[j] = tmp
			if bonds.size() > 2 and not evos.is_empty():   # leave room for one of his own evolutions
				bonds = bonds.slice(0, 2)
			bonds.append_array(evos)
			return bonds.slice(0, 3)
	var picks := Cards.draw(_draw_levels(), 3, rng, run_level, false, fielded, _hero_id, _talents, _hero_lv)
	# EVOLUTIONS EARNED, NOT HANDED OUT (Rudy 2026-12-02): an evolution whose main card is at its top level
	# and whose partner was taken once sits in the MIDDLE slot of every pick until it is taken; a bond that
	# is ready takes the first slot. Nothing is forced: the player may still take a plain card.
	# the PARTNER of a main card that is at its top and has no partner yet is dealt into the last slot: from there the
	# evolution is one pick away (2026-12-02, with the main card + partner rule; see Cards._weight)
	for f in Cards.evos_open(_hero_id, _hero_lv, card_levels, _drone_on):
		var mn := String(Cards.FUSIONS[f].parts[0])
		var pt := String(Cards.FUSIONS[f].parts[1])
		if not Cards.CARDS.has(mn) or not Cards.CARDS.has(pt) or Cards.CARDS[pt].has("building"):
			continue
		if Cards.CARDS[pt].has("hero") and String(Cards.CARDS[pt].hero) != _hero_id:
			continue
		if int(card_levels.get(mn, 0)) >= Cards.evo_level(mn) and int(card_levels.get(pt, 0)) == 0 and Cards.open_for(pt, _hero_id, _hero_lv) and not picks.has(pt):
			if picks.size() >= 3:
				picks[2] = pt
			else:
				picks.append(pt)
			break
	var ready := Cards.evos_ready(_hero_id, _hero_lv, card_levels, _drone_on)
	var bonds_ready := Cards.bonds_open(card_levels, _fielded())
	if not ready.is_empty():
		if picks.size() >= 3:   # a full pick: the middle card gives way (a short one, the pool running dry, gains it)
			picks[1] = ready[0]
		else:
			picks.append(ready[0])
	if not bonds_ready.is_empty() and not picks.has(bonds_ready[0]):
		if picks.size() >= 3:
			picks[0] = bonds_ready[0]   # (never the evolution in the middle)
		else:
			picks.append(bonds_ready[0])
	return picks

# Chain Spark: lightning jumps from a hit bug to the nearest others.
func _chain(from: Dictionary, count: int, dmg: float) -> void:
	var near: Array = []
	for o in enemies:
		if o.id != from.id and o.hp > 0.0 and o.pos.distance_to(from.pos) < 160.0:
			near.append(o)
	near.sort_custom(func(a, b): return a.pos.distance_squared_to(from.pos) < b.pos.distance_squared_to(from.pos))
	for i in mini(count, near.size()):
		var o: Dictionary = near[i]
		if _can_hurt(o):
			_hevo_own(dmg, o)   # a chain spark counts as the hero s (the damage list)
		o.hp -= dmg if _can_hurt(o) else 0.0
		stat_pilot_dmg += dmg
		zaps.append({"a": from.pos, "b": o.pos, "life": 0.22, "seed": rng.randf() * 100.0})
		_fx_add("spark", o.pos, 26.0, 0.2, rng.randf() * TAU, 1.6, Color(0.7, 0.9, 1.0))

# Gem Barrage: a fan of bolts at the nearest bugs.
func _gem_barrage() -> void:
	var from := _muzzle_world()
	var targets: Array = enemies.filter(func(e): return e.pos.y > 80.0)
	targets.sort_custom(func(a, b): return a.pos.distance_squared_to(from) < b.pos.distance_squared_to(from))
	for k in 6:
		var dir := Vector2.UP.rotated(lerpf(-0.5, 0.5, k / 5.0))
		if not targets.is_empty():
			dir = (Vector2(targets[k % targets.size()].pos) - from).normalized()
		_fire(from + dir * 4.0, dir)
	_burst(from, 18.0, Cards.COLOR.fusion, 8)

# Bastion: the shield breaks outward, hurting and shoving back every bug near the dome.
func _bastion_blast() -> void:
	var c := Vector2(FIELD_W / 2, BASE_Y)
	for e in enemies:
		if e.pos.distance_to(c) < 330.0:
			e.hp -= (6.0 * damage_mult) if _can_hurt(e) else 0.0
			if not _is_boss(e):
				e.pos += (e.pos - c).normalized() * 70.0
	_fx_add("nova", c + Vector2(0, -60), 220.0, 0.6, 0.0, 1.8, Color(0.55, 0.85, 1.0))
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	shake = maxf(shake, 0.5)

# The drone sidekick (Gear > Drone, DroneData): one drone flies beside the pilot and
# shoots with its pod. Scout fires faster, Striker hits harder and further, Warden
# also blocks an enemy shot near the pilot every few seconds.
# The drone follows on a spring (dev147, motion item 26 c): it lags behind the pilot when
# he moves, overshoots a little and settles, bobbing on its own; it banks into the motion.
var _drone_p := Vector2.ZERO        # where the drone is now
var _drone_v := Vector2.ZERO        # and how fast it is going
var _drone_bank := 0.0              # lean from its sideways speed
# HELPERS STAY SMALL (Rudy 2026-11-26): the drone must read as an extension of the hero, not a bulky
# thing on his side that overshadows him. One dial for the drone s whole picture; it also flies closer in.
const DRONE_SCALE := 0.7
const DRONE_K := 60.0               # spring stiffness
const DRONE_DAMP := 10.0            # damping (a little under critical: a small overshoot)

func _drone_pos() -> Vector2:
	return _drone_p

func _drone_target() -> Vector2:
	return soldier_pos + Vector2(-42.0, 12.0 + sin(time_alive * 3.0) * 3.0)

func _update_drone(delta: float) -> void:
	_drone_flash = maxf(_drone_flash - delta, 0.0)
	_drone_beam.life = maxf(float(_drone_beam.get("life", 0.0)) - delta, 0.0)
	if not _drone_on:
		return
	var tgt := _drone_target()
	if _drone_p == Vector2.ZERO:
		_drone_p = tgt
	# a damped spring toward the spot beside the pilot (stable at 30-120 fps)
	var dt := minf(delta, 0.05)
	_drone_v += ((tgt - _drone_p) * DRONE_K - _drone_v * DRONE_DAMP) * dt
	_drone_p += _drone_v * dt
	_drone_bank = lerpf(_drone_bank, clampf(_drone_v.x / 600.0, -0.35, 0.35), minf(1.0, dt * 8.0))
	_drone_tilt = lerpf(_drone_tilt, _drone_bank, minf(1.0, dt * 4.0))   # the thrusters follow a beat later
	var body: Dictionary = DroneData.BODIES[_drone.body]
	var pod: Dictionary = DroneData.PODS[_drone.pod]
	var p := _drone_pos()
	# Warden: swats one enemy shot near the pilot every few seconds (before the support pods' early return:
	# with the Repair or Magnet Pod fitted it never blocked a shot; night round 5)
	if body.has("guard"):
		_drone_guard = maxf(_drone_guard - delta, 0.0)
		if _drone_guard <= 0.0:
			for b in enemy_bullets:
				if b.pos.distance_to(soldier_pos) < 70.0:
					_drone_beam = {"a": p, "b": b.pos, "life": 0.15, "col": Color(0.71, 0.55, 1.0)}
					_burst(b.pos, 8.0, Color(0.71, 0.55, 1.0), 6)
					_burst_gone(b)   # ENEMY STYLES: one rivet of a burst swatted = the whole burst, as one rivet was before
					b.pos = Vector2(-999, -999)
					_drone_guard = float(body.guard)
					break
	# support pods (dev172, DESIGN-turrets-drones.md): a job instead of guns
	match DroneData.pod_job(String(_drone.pod)):
		"repair":
			# patches the base shield a little every second (the shield never regenerates on its own)
			if shield < shield_max:
				shield = minf(shield + float(pod.get("heal", 1.5)) * delta, shield_max)
				if rng.randf() < delta * 2.0:
					_drone_beam = {"a": p, "b": Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY * 0.6), "life": 0.25, "col": Color(0.4, 1.0, 0.8)}
			_drone_aim = lerp_angle(_drone_aim, -PI / 2.0, delta * 3.0)
			return
		"magnet":
			# gathers gems and coins near it and brings them to the pilot
			for g in gems:
				if Vector2(g.pos).distance_to(p) < float(pod.get("reach", 150.0)):
					g.pos = Vector2(g.pos).move_toward(soldier_pos, 300.0 * delta)
			_drone_aim = lerp_angle(_drone_aim, -PI / 2.0, delta * 3.0)
			return
	var best := {}
	var bd: float = float(body.range)
	for e in enemies:
		var d: float = p.distance_to(e.pos)
		if e.pos.y > 90.0 and d < bd:
			bd = d
			best = e
	if _ks_on("K3") and _ks_last_hit >= 0:   # Wingman Link: the drone shoots what the hero last hit (when it is in reach)
		for e in enemies:
			if int(e.id) == _ks_last_hit and float(e.hp) > 0.0 and e.pos.y > 90.0 and p.distance_to(e.pos) < float(body.range):
				best = e
				break
	if best.is_empty():
		_drone_aim = lerp_angle(_drone_aim, -PI / 2.0, delta * 3.0)
		return
	_drone_aim = lerp_angle(_drone_aim, (Vector2(best.pos) - p).angle(), minf(1.0, delta * 10.0))
	_drone_cd -= delta * float(body.rate) * DroneData.rate_bonus(int(_drone.level)) * _evo_drone_rate * (PULSE_DRONE_RATE if _pulse_drone_t > 0.0 else 1.0) * _lab_drone_rate * (2.0 if _ks_overclock > 0.0 else 1.0)   # Hangar in slot 1: the pulse scrambles the drone; the Research Tree: Drone Feed, Overclock
	if _drone_cd > 0.0:
		return
	_drone_cd = float(pod.every)
	_drone_flash = 0.12
	var dmg: float = DroneData.shot_base(_weapon_lv) * float(pod.damage) * float(body.dmg) * DroneData.level_mult(int(_drone.level)) * DroneData.dmg_bonus(int(_drone.level)) * DroneData.star_mult(_drone)   # its own element is applied on the hit (_drone_mult)
	# round 2 body passives: the Night Bat crits, the Wisp phases through a bug, the Spark Bot arcs
	var d_lucky: bool = rng.randf() < float(body.get("crit", 0.0))
	if not d_lucky and _ks_on("K3") and _lab_crit > 0.0 and rng.randf() < _lab_crit:   # Wingman Link: the Lab's crit rate only
		d_lucky = true
	if d_lucky:
		dmg *= _crit_dmg
	var d_pierce: int = 1 if body.get("phase", false) else 0
	var d_arc: int = int(body.get("arc", 0))
	var dir := Vector2.from_angle(_drone_aim)
	match String(_drone.pod):
		"beam":
			# instant hit: a purple line to the target
			dmg *= _drone_mult   # the beam hits now: the drone element
			if d_arc > 0:
				_chain(best, d_arc, dmg * 0.6)   # the Spark Bot's beam arcs on
			best.hp -= dmg if _can_hurt(best) else 0.0
			_show_dmg(best, dmg, false, _drone_mult)
			stat_pilot_dmg += dmg
			_count_dmg("drone", dmg, best)
			_drone_beam = {"a": p + dir * 14.0, "b": best.pos, "life": 0.18, "col": Color(0.8, 0.5, 1.0)}
			_fx_add("impact", best.pos, 24.0, 0.2, 0.0, 1.6, Color(0.85, 0.6, 1.0))
		"missile":
			bullets.append({"pos": p + dir * 12.0, "vel": dir * 260.0, "dmg": dmg, "r": 12.0, "tid": int(best.id), "col": "missile", "drone": true, "lucky": d_lucky, "pierce_left": d_pierce, "weld": d_arc,
				"big": false, "pierce": false, "hits": [], "homing": int(best.id), "splash": float(pod.splash)})
		_:
			for s in [-1.0, 1.0]:
				var off: Vector2 = dir.orthogonal() * 5.0 * float(s)
				bullets.append({"pos": p + dir * 12.0 + off, "vel": dir * 500.0, "dmg": dmg, "r": 9.0, "tid": int(best.id), "col": "cyan", "drone": true, "lucky": d_lucky, "pierce_left": d_pierce, "weld": d_arc,
					"big": false, "pierce": false, "hits": []})

func _draw_drone() -> void:
	if not _drone_on:
		return
	var p := _drone_pos()
	var rot := _drone_aim + PI / 2.0   # the painted drones face up
	var pt: Texture2D = _tex["pod_" + DroneData.pod_art(String(_drone.pod))]
	var bt: Texture2D = _tex["body_" + String(_drone.body)]
	var bw := 46.0 * DRONE_SCALE
	var bh: float = bw * bt.get_height() / bt.get_width()
	var pw := 18.0 * DRONE_SCALE
	var ph: float = pw * pt.get_height() / pt.get_width()
	var sq := Vector2(1.0 - absf(_drone_bank) * 0.25, 1.0)
	var hull_key := "hull_" + String(_drone.body)
	if _tex.has(hull_key):
		# Luna's parts (dev160): hull, left and right thrusters. The thrusters follow the
		# hull's bank a beat late (follow-through) and their props spin.
		var look: Dictionary = DRONE_PARTS[_drone.body]
		var ht: Texture2D = _tex[hull_key]
		var hw: float = float(look.hull_w) * DRONE_SCALE
		var hh: float = hw * ht.get_height() / ht.get_width()
		var base := Transform2D(rot + _drone_bank, sq, 0.0, p)
		for side in [-1.0, 1.0]:
			var tt: Texture2D = _tex["thruster_%s_%s" % ["l" if side < 0.0 else "r", String(_drone.body)]]
			var th: float = float(look.thr_h) * DRONE_SCALE
			var tw: float = th * tt.get_width() / tt.get_height()
			var at := Vector2(side * (hw * 0.5 + tw * float(look.thr_out)), float(look.thr_y) * hh)
			# lagging tilt, plus a spin for the ring props (the picture turns round its centre)
			var spin: float = time_alive * 9.0 * side if look.spin else 0.0
			if float(look.get("flap", 0.0)) > 0.0:   # wings and fins beat, mirrored on each side
				spin = -side * sin(time_alive * 7.0) * float(look.flap)
			draw_set_transform_matrix(base * Transform2D(_drone_tilt * 0.5 + spin, at))
			draw_texture_rect(tt, Rect2(-tw * 0.5, -th * 0.5, tw, th), false)
		draw_set_transform_matrix(base)
		draw_texture_rect(pt, Rect2(-pw * 0.5, -hh * 0.35 - ph * 0.5, pw, ph), false)
		draw_texture_rect(ht, Rect2(-hw * 0.5, -hh * 0.5, hw, hh), false)
		if _tex.has("extra_" + String(_drone.body)):   # the Wisp's middle fin, trailing
			var et: Texture2D = _tex["extra_" + String(_drone.body)]
			var eh: float = hh * 0.9
			var ew: float = eh * et.get_width() / et.get_height()
			draw_set_transform_matrix(base * Transform2D(sin(time_alive * 5.0) * 0.12, Vector2(0, hh * 0.35)))
			draw_texture_rect(et, Rect2(-ew * 0.5, 0.0, ew, eh), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	# the body banks into its sideways motion and squeezes a touch as it does (3D feel)
	draw_set_transform(p, rot + _drone_bank, sq)
	draw_texture_rect(pt, Rect2(-pw * 0.5, -bh * 0.35 - ph * 0.5, pw, ph), false)
	draw_texture_rect(bt, Rect2(-bw * 0.5, -bh * 0.5, bw, bh), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# Luna's drone parts (dev160): how wide the hull is drawn, how tall a thruster is, how far
# out from the hull's edge it sits (as a share of its own width), its height on the hull
# (share of hull height, 0 = centre), and whether its ring prop spins.
const DRONE_PARTS := {
	"scout":   {"hull_w": 30.0, "thr_h": 20.0, "thr_out": 0.35, "thr_y": 0.0, "spin": true},
	"striker": {"hull_w": 36.0, "thr_h": 34.0, "thr_out": 0.25, "thr_y": 0.0, "spin": false},
	"warden":  {"hull_w": 32.0, "thr_h": 32.0, "thr_out": 0.3, "thr_y": 0.0, "spin": false},
	# round 2 (Luna, dev184): wings and fins ride the hull's edge; "flap" = the pair beats slowly
	"spark":   {"hull_w": 30.0, "thr_h": 14.0, "thr_out": 0.2, "thr_y": 0.05, "spin": false, "flap": 0.0},
	"wisp":    {"hull_w": 24.0, "thr_h": 30.0, "thr_out": 0.1, "thr_y": 0.3, "spin": false, "flap": 0.25},
	"bat":     {"hull_w": 18.0, "thr_h": 26.0, "thr_out": 0.05, "thr_y": -0.05, "spin": false, "flap": 0.35},
}
var _drone_tilt := 0.0   # the thrusters' lagging bank

# on the light layer: the pod's muzzle flash and beams
func _draw_drone_light() -> void:
	# round 2 bodies: Luna's glow layer (eyes, core, coil) breathing over the hull
	if _drone_on and _tex.has("glow_" + String(_drone.body)) and _tex.has("hull_" + String(_drone.body)):
		var gt: Texture2D = _tex["glow_" + String(_drone.body)]
		var ht2: Texture2D = _tex["hull_" + String(_drone.body)]
		var k: float = float(DRONE_PARTS[_drone.body].hull_w) * DRONE_SCALE / ht2.get_width()
		var gs := gt.get_size() * k
		var ga: float = 0.55 + 0.25 * sin(time_alive * 3.0) + 0.6 * _drone_flash / 0.12
		_fx.draw_set_transform(_drone_pos(), _drone_aim + PI / 2.0 + _drone_bank, Vector2(1.0 - absf(_drone_bank) * 0.25, 1.0))
		_fx.draw_texture_rect(gt, Rect2(-gs * 0.5, gs), false, Color(1, 1, 1, clampf(ga, 0.0, 1.0)))
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if float(_drone_beam.get("life", 0.0)) > 0.0:
		var a: float = float(_drone_beam.life) / 0.18
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_fx.draw_line(_drone_beam.a, _drone_beam.b, Color(_drone_beam.col, a), 3.0, true)
		_fx.draw_line(_drone_beam.a, _drone_beam.b, Color(1, 1, 1, a), 1.0, true)
	if _drone_on and _drone_flash > 0.0:
		var ft: Texture2D = _fx_tex["drone_flash_" + String(_drone.pod)]
		var p := _drone_pos() + Vector2.from_angle(_drone_aim) * 22.0
		var fw := 30.0
		_fx.draw_set_transform(p, _drone_aim, Vector2.ONE)
		_fx.draw_texture_rect(ft, Rect2(0, -fw * ft.get_height() / ft.get_width() * 0.5, fw, fw * ft.get_height() / ft.get_width()), false, Color(1, 1, 1, _drone_flash / 0.12))
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# the streak a Spark Mote leaves when it hops ("blink" move): three thin jagged segments from where it
# was to where it is, yellow with a white middle, gone in BLINK_T seconds
const BLINK_T := 0.12
var _blinks: Array = []   # {a, b, life, seed}

func _draw_blinks() -> void:
	for z in _blinks:
		var a: float = clampf(float(z.life) / BLINK_T, 0.0, 1.0)
		var d: Vector2 = Vector2(z.b) - Vector2(z.a)
		var nrm: Vector2 = d.orthogonal().normalized()
		var k1: float = 5.0 + 3.0 * sin(float(z.seed))
		var pts := PackedVector2Array([z.a, Vector2(z.a) + d * 0.36 + nrm * k1, Vector2(z.a) + d * 0.64 - nrm * k1 * 0.8, z.b])
		_fx.draw_polyline(pts, Color(1.0, 0.91, 0.23, 0.7 * a), 2.6, true)
		_fx.draw_polyline(pts, Color(1.0, 0.99, 0.91, a), 1.1, true)

# spark arcs: short jagged lines on the light layer
func _draw_zaps() -> void:
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_blinks()
	for z in zaps:
		var a: float = clampf(z.life / 0.22, 0.0, 1.0)
		if _p1.has("arc_bolts_0"):   # Luna s lightning: one of four bolts, stretched from end to end
			var zd: Vector2 = Vector2(z.b) - Vector2(z.a)
			var zl: float = zd.length()
			var zw: float = clampf(zl * 0.7, 30.0, 110.0)
			var zt: Texture2D = _p1["arc_bolts_%d" % ((int(float(z.seed)) + int(time_alive * 16.0)) % 4)]
			_fx.draw_set_transform(z.a, zd.angle() - PI * 0.5, Vector2.ONE)
			_fx.draw_texture_rect(zt, Rect2(-zw * 0.5, 0.0, zw, zl), false, Color(z.get("col", Color(0.75, 0.9, 1.0)), a))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		var pts := PackedVector2Array()
		var n := 6
		for k in n + 1:
			var t := float(k) / n
			var p: Vector2 = Vector2(z.a).lerp(z.b, t)
			if k > 0 and k < n:
				var nrm: Vector2 = (Vector2(z.b) - Vector2(z.a)).orthogonal().normalized()
				p += nrm * sin(z.seed + k * 2.3 + time_alive * 40.0) * 7.0
			pts.append(p)
		var zc: Color = z.get("col", Color(0.6, 0.85, 1.0))   # healers zap green (variants)
		_fx.draw_polyline(pts, Color(zc, a), 2.0, true)
		_fx.draw_polyline(pts, Color(1, 1, 1, a), 1.0, true)

# Stage Cleared / Base Lost, in the glass style (Rudy, dev111): the title, three big
# stars that pop in one by one, the objectives that earned them (or didn't), the
# rewards on glass tiles, what unlocked, then Next stage / Play again / Hub.
func _show_end(won: bool) -> void:
	floaters.clear()   # (a "WAVE 1" or a last hit number stayed frozen behind the end card: overnight UI review 2026-12-05)
	_ann_q.clear()
	queue_redraw()
	for c in _end_panel.get_children():
		c.queue_free()
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.72)
	dim.set_meta("flat", true)   # a plain tint, the fight stays sharp behind (Rudy 2026-12-02: "very blurry" when the stage clear pops up)
	dim.position = Vector2(0, -_safe_top)
	dim.size = get_viewport_rect().size
	_end_panel.add_child(dim)
	var w := 350.0
	var p := UIKit.panel(18)
	p.custom_minimum_size = Vector2(w, 0)
	p.position = Vector2(FIELD_W * 0.5 - w * 0.5, HUD_H + 10)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 9)
	var area_done: bool = won and StageData.boss_kind(stage) == "boss" and not elite and not _is_trial() and not horde
	var title := "AREA COMPLETE" if area_done else ("STAGE CLEARED" if won else ("HERO DOWN" if pilot_hp <= 0.0 else "BASE LOST"))   # (it said BASE LOST when it was the hero who fell)
	if horde:
		title = "NEW BEST!" if _horde_new_best else "HORDE OVER"
	if not etrial.is_empty():   # an element trial (Promotion)
		title = "STEP CLEARED" if won else "TRIAL FAILED"
	if boss_rush:
		title = "NEW BEST!" if bool(_rush.get("new_best", false)) else "RUSH OVER"
	if daily:
		title = "MISSION CLEARED" if won else "MISSION FAILED"
	if bounty != "":
		title = "BOUNTY WON" if won and bool(_bounty.get("paid", false)) else ("STAGE CLEARED" if won else "BOUNTY FAILED")
	if event_run:
		title = "EVENT CLEARED" if won else "EVENT LOST"
	if run_mode:
		title = ("EXPEDITION WON" if bool(_run.get("won", false)) else ("STAGE CLEARED" if _run_node0 == "boss" else "STOP CLEARED")) if won else ("EXPEDITION OVER" if Runs.over(_run) else "LIFE LOST")   # (a lost fight costs a life; the run ends with the last one)
	if promo >= 0:   # a promotion trial (Promotion)
		title = "PROMOTED!" if _promoted else ("TRIAL CLEARED" if won else "TRIAL FAILED")
	var t := UIKit.label(title, 24, UIKit.GOLD if won or (horde and _horde_new_best) or (boss_rush and bool(_rush.get("new_best", false))) else Color(1.0, 0.4, 0.45), HORIZONTAL_ALIGNMENT_CENTER)   # (a new best in an endless mode is good news, not red)
	t.add_theme_font_override("font", title_font)
	v.add_child(t)
	if _season_xp > 0:
		v.add_child(UIKit.label(("SEASON TIER %d!   " % Season.tier(_read_save()) if _season_up else "") + "+%d season XP" % _season_xp, 12, UIKit.GOLD if _season_up else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if event_run:
		v.add_child(UIKit.label("%s  ·  +%d event points  (%d)" % [String(Events.theme().name).to_upper(), _event_points, int(Events.state(_read_save()).points)], 13, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	if boss_rush and not _rush.is_empty():
		v.add_child(UIKit.label("%d %s cleared  ·  %s  ·  best %d" % [wave_index, "round" if wave_index == 1 else "rounds", BossRush.time_text(time_alive), int(BossRush.best(_read_save()).n)], 13, UIKit.GOLD if bool(_rush.new_best) else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		if Progress.reward_text(_rush.reward) != "":   # (no rounds cleared: no reward line, it left an empty gap)
			v.add_child(UIKit.label(("MILESTONE:  " if bool(_rush.first) else "") + Progress.reward_text(_rush.reward), 12, UIKit.GOLD if bool(_rush.first) else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if daily:
		var dgot := int(_daily_res.get("steps", 0))
		v.add_child(UIKit.label("%s  ·  %s" % [String(Promotion.daily_scenario().name).to_upper(), ("step %d of 3" % dgot) if won else "no step today yet" if Promotion.daily_steps_taken(_read_save()) == 0 else "your steps are kept"], 13, UIKit.GOLD if won else UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		if not _daily_reward.is_empty():
			var drp := Progress.reward_text(_daily_reward).split(" + ")   # up to three rewards: a second line keeps the card on the screen
			v.add_child(UIKit.label("TODAY'S REWARD:  " + " + ".join(drp.slice(0, 2)) + ("\n+ " + " + ".join(drp.slice(2)) if drp.size() > 2 else ""), 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		elif won:
			v.add_child(UIKit.label("Already claimed today", 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		if won and dgot < 3:
			v.add_child(UIKit.label("Still open today:  " + Promotion.daily_step(dgot), 11, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		if bool(_daily_res.get("streak_up", false)):
			v.add_child(UIKit.label("STREAK  ·  day %d" % int(_daily_res.streak), 12, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
	if bounty != "":
		v.add_child(UIKit.label("BOUNTY  ·  %s" % Bounties.name_of(stage).to_upper(), 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
		if bool(_bounty.get("paid", false)):
			var brp := Progress.reward_text(_bounty.reward).split(" + ")   # three to five rewards: a second line keeps the card on the screen
			v.add_child(UIKit.label("REWARD:  " + " + ".join(brp.slice(0, 2)) + ("\n+ " + " + ".join(brp.slice(2)) if brp.size() > 2 else ""), 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))   # (the title and the line above already say BOUNTY; the second line starts with + like Today's Mission)
		elif String(_bounty.get("why", "")) != "":   # a win already paid, or a loss: "Your N power is back" (it was written and never shown)
			v.add_child(UIKit.label(String(_bounty.get("why", "")), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
	if promo >= 0:
		v.add_child(UIKit.label("RANK TRIAL  ·  %s" % String(Promotion.RANKS[promo].name).to_upper(), 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		if horde:
			v.add_child(UIKit.label("HORDE  ·  WAVE %d REACHED  ·  BEST %d" % [wave_index + 1, (wave_index + 1) if _horde_new_best else _horde_best], 13, Color(1.0, 0.6, 0.3), HORIZONTAL_ALIGNMENT_CENTER))   # (the best the save keeps: a run that fell in the wave it started at is no best)
			if int(_horde_pay.get("miles", 0)) > 0:
				v.add_child(UIKit.label("MILESTONE:  " + Progress.reward_text(_horde_pay.reward), 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
			else:
				v.add_child(UIKit.label("Next prize: clear wave %d" % Horde.next_mile(_read_save()), 12, UIKit.SOFT, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			v.add_child(UIKit.label(("%s  ·  STAGE %d OF %d" % [Runs.exp_name(int(_run.get("exp", 1))).to_upper(), _run_stage0 + 1, int(_run.get("stages", 1))]) if run_mode else "%s %d  ·  %s" % ["ELITE" if elite else "STAGE", stage, ("HEAT %d" % heat) if heat > 0 else StageData.stage_name(stage).to_upper()], 13, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
			if run_mode and not won and not Runs.over(_run):   # LIFE LOST: how many are left (the Leave pop-up says "It costs a life", the card never said what remains)
				var lv_left: int = Runs.lives_left(_run)
				v.add_child(UIKit.label("%d %s left" % [lv_left, "life" if lv_left == 1 else "lives"], 12, Color(1.0, 0.6, 0.6), HORIZONTAL_ALIGNMENT_CENTER))
	if _promoted:
		var pr := Promotion.rank(_read_save())
		v.add_child(UIKit.label("RANK: %s" % String(Promotion.RANKS[promo].name).to_upper(), 16, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(UIKit.label("For good: %s" % Promotion.bonus_text(pr), 12, Color(0.85, 0.92, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	elif not etrial.is_empty():
		v.add_child(UIKit.label("%s TRIAL  ·  STEP %d / %d" % [Heroes.element_name(String(etrial.el)).to_upper(), int(etrial.step) + 1, Promotion.ETRIAL_STEPS], 13, Heroes.element_color(String(etrial.el)), HORIZONTAL_ALIGNMENT_CENTER))
		if won:
			v.add_child(UIKit.label(("FIRST CLEAR:  " if _etrial_first else "REPLAY:  ") + Progress.reward_text(_etrial_reward), 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			v.add_child(UIKit.label("Enemies are x%.1f tougher here. Level up and come back." % Promotion.etrial_hp(int(etrial.step)), 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	elif promo >= 0 and not won:
		v.add_child(UIKit.label("Enemies are x%.2f tougher here. Upgrade and come back." % Promotion.hp_mult(promo), 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	# three stars, popping in one after another (none in a trial)
	var got: int = _stars_got if won and not elite and not _is_trial() else (int(_daily_res.get("steps", 0)) if daily else 0)   # (Today s Mission: its steps)
	var srow := HBoxContainer.new()
	srow.alignment = BoxContainer.ALIGNMENT_CENTER
	srow.add_theme_constant_override("separation", 14)
	for i in 3:
		var s := Control.new()
		s.custom_minimum_size = Vector2(54, 54)
		s.pivot_offset = Vector2(27, 27)
		var on := i < got
		s.draw.connect(func():
			var pts := _star_pts(Vector2(27, 29), 25.0 if i == 1 else 21.0)
			if on:
				s.draw_colored_polygon(pts, UIKit.GOLD)
			else:
				s.draw_colored_polygon(pts, Color(0.12, 0.14, 0.22, 0.9))
			var closed := pts.duplicate()
			closed.append(pts[0])
			s.draw_polyline(closed, Color(1, 0.95, 0.7) if on else Color(0.4, 0.45, 0.6), 1.4, true))
		s.scale = Vector2.ZERO
		var tw := s.create_tween()
		tw.tween_interval(0.25 + 0.3 * i)
		tw.tween_property(s, "scale", Vector2(1.25, 1.25) if on else Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(s, "scale", Vector2.ONE, 0.12)
		srow.add_child(s)
	var obj_rows: Array = []   # the first thing to go when the card would not fit a short phone
	var show_stars: bool = won and not elite and not horde and not boss_rush and (daily or not _is_trial())
	if not show_stars:   # never shown: freed here, or it stayed an orphan with its three tweens (night round 6)
		srow.free()
	if show_stars:   # only where stars are earned (Today s Mission shows its three steps as the stars)
		v.add_child(srow)
		# why each star was earned or missed
		for o in _objectives(won):
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var ok: bool = o.state == "done" or o.state == "ok"
			row.add_child(UIKit.label("✓" if ok and won else ("✗" if o.state == "fail" or not won else "·"), 14, Color(0.5, 1.0, 0.55) if ok and won else Color(1.0, 0.45, 0.45)))
			var tl := UIKit.label(String(o.text), 13, Color.WHITE if ok and won else UIKit.MUTED)
			tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(tl)
			v.add_child(row)
			obj_rows.append(row)
	if area_done:
		var nxt_area := StageData.area_index(stage) + 1
		v.add_child(UIKit.label("%s cleared!" % StageData.area(stage).name, 14, UIKit.CYAN, HORIZONTAL_ALIGNMENT_CENTER))
		if nxt_area < StageData.AREAS.size():
			v.add_child(UIKit.label("Next planet: %s" % StageData.AREAS[nxt_area].name, 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
		# the Area 1 boss earns the Commander suit (PilotRig.COMMANDER_STAGE), said once
		if stage == PilotRig.COMMANDER_STAGE and not _is_trial() and not bool(_read_save().get("commander_seen", false)):
			_write_save({"commander_seen": true})
			# (only while Rook starts in the rookie suit: since 2026-12-02 he wears the Commander armour from stage 1 and
			# the clean Heroes page has no suit switch, so the card promised a reward that changed nothing; night round 2)
			if PilotRig.ROOKIE_SUIT and not UIKit.CLEAN:
				var suit_l := UIKit.label("NEW SUIT: COMMANDER ARMOUR", 16, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
				suit_l.add_theme_font_override("font", title_font)
				v.add_child(suit_l)
				v.add_child(UIKit.label("Wear it from the Heroes page", 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	if not _boss_trophy.is_empty():   # the first clear of a planet boss: its trophy, a gold line of its own
		v.add_child(_boss_trophy_row())
	if not _heat_got.is_empty():   # HEAT: a step cleared the first time
		v.add_child(_heat_row())
	# rewards on glass tiles
	var rw := HBoxContainer.new()
	rw.add_theme_constant_override("separation", 8)
	# FEWER, CLEARER NUMBERS (first-hour audit): the salvage coins go into the coin tile (one coin number, not
	# two coin pictures), the first-clear XP is already in the XP tile (its line under the tiles is gone)
	var coin_all := coins_earned + (int(_gear_got.get("coins", 0)) if not _gear_got.is_empty() else 0)
	# THE LOOT AS ONE POD (SETTLED-2026-12-07.md FIRST-HOUR FIXES (f): the stage 5 and 10 cards were a wall of nine to
	# eleven unlabelled tiles): every part, material and shard this fight paid folds into ONE pod picture with the total
	# count; a tap opens the full list (Rewards.token, the house prize token). It takes the kills tile's place.
	var loot_r := _loot_reward()
	var loot_n := 0
	for it in Rewards.items(loot_r):
		loot_n += int(Dictionary(it).get("n", 0))
	for spec in [["ic_coin", "+" + _grp(coin_all), UIKit.GOLD], ["q_xp", "+" + _grp(_xp_gain), Color(0.85, 0.75, 1.0)], ["pod" if loot_n > 0 else "ic_kills", _grp(kills), Color.WHITE]]:
		if String(spec[0]) == "pod":
			rw.add_child(_loot_pod(loot_r, loot_n))
			continue
		var tile := UIKit.panel(12)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tv := HBoxContainer.new()   # a picture and a number: no words (coins, pilot XP, kills)
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.add_theme_constant_override("separation", 4)
		var tic := TextureRect.new()
		tic.texture = UIKit.ic(String(spec[0]))
		tic.custom_minimum_size = Vector2(22, 22)
		tic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if String(spec[0]).begins_with("ic_") or String(spec[0]).begins_with("st_") or String(spec[0]).begins_with("q_"):
			tv.add_child(tic)
		else:   # (a word for a row without a picture; kills has Luna's ic_kills now)
			tic.free()
			tv.add_child(UIKit.label(String(spec[0]), 10, UIKit.MUTED))
		var tnum := UIKit.label(spec[1], 16, spec[2], HORIZONTAL_ALIGNMENT_CENTER)
		tnum.add_theme_font_override("font", title_font)
		tv.add_child(tnum)
		tile.add_child(_padded(tv, 4, 0, 4))
		rw.add_child(tile)
		_tip_on(tile, {"ic_coin": "Coins", "q_xp": "Pilot XP" + (" (first clear +%d)" % _xp_bonus if _xp_bonus > 0 else ""), "ic_kills": "Enemies destroyed"}.get(String(spec[0]), ""))
	v.add_child(rw)
	# THE ONE HEADLINE beside the pod: the hero the first boss gave, his face and his name (the loot is in the pod)
	if _gift_got != "":
		var loot := Control.new()   # (only gathers the tile; _loot_rows lays it out)
		var gp := "res://heroes/%s/portrait.png" % Heroes.art_id(_gift_got)
		loot.add_child(_loot_tile(load(gp) if ResourceLoader.exists(gp) else UIKit.ic("ic_rank"), "HERO", UIKit.GOLD, String(Heroes.ROSTER[_gift_got].name)))
		v.add_child(UIKit.label("%s JOINS YOU" % String(Heroes.ROSTER[_gift_got].name).to_upper(), 14, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
		v.add_child(_loot_rows(loot))
		loot.queue_free()
	# who did the damage, best first (moved here from the pause menu)
	# (not on the first win of a save, nor when the hero alone did it all: "100%" says nothing; first-hour audit)
	var dmg_block: Control = null
	if not _first_win and _dmg_sources() > 1:
		dmg_block = _dmg_rows(true)
		v.add_child(dmg_block)
	if _level_after > _level_before:   # (+30 Fuel with it once Fuel is in use: Energy.LEVEL_FUEL, _end_run)
		v.add_child(UIKit.label("PILOT LEVEL %d!" % _level_after + ("   +%d %s" % [_fuel_got, Energy.WORD.to_upper()] if _fuel_got > 0 else ""), 15, Color(0.85, 0.75, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	var loss_fix := {}   # (a lost campaign stage: the hero upgrade he can pay for now; its line, and the gold button below)
	if not won and not horde and not boss_rush:   # (those two already say the wave they reached)
		v.add_child(UIKit.label("Reached wave %d of %d" % [mini(wave_index + 1, waves.size()), waves.size()], 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
		if not _is_trial() and not elite:   # ONE line on what to do about it (first-30-minutes review: a loss gave no advice)
			loss_fix = _loss_fix()
			# (no wrap of its own: a wrapping label with no width yet measured one letter a line, and the loss card stood
			# about 500 px taller than its contents; _end_place wraps a line that is wider than the card)
			# (with an upgrade to pay for, the gold button under it says "Ascend Rook": the line said the same words again,
			# so it gives the fight tip instead: what went wrong. Visual check v_fight, 2026-12-03)
			v.add_child(UIKit.label(_loss_tip(not loss_fix.is_empty()), 12, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER))
	var sp := Control.new(); sp.custom_minimum_size = Vector2(0, 4)
	v.add_child(sp)
	var has_next: bool = won and stage < StageData.MAX_STAGE and not _is_trial() and (not elite or stage < StageData.elite_top(_read_save()))   # (Elite never runs past its ladder: it used to start one stage beyond)
	if has_next:
		var nxt := UIKit.gold_button("Next stage", 17)
		nxt.custom_minimum_size = Vector2(0, 46)
		var from_stage := stage   # ONE step only (Rudy 2026-12-02: stage 10 was skipped, 11 started): the count and a tap, or a double tap, each ran stage += 1
		nxt.pressed.connect(func():
			if stage != from_stage or not _end_panel.visible:
				return
			if not Energy.try_play(_end_sheet_host(), elite, stage + 1):   # a stage costs power tokens (stages 1-5 free)
				return
			_write_save({"selected_stage": stage + 1, ("stage_elite" if elite else "stage_std"): stage + 1})   # (and that ladder's own pick on Home)
			stage += 1
			_start_stage()
			_undim(1.0, 0.3))   # the new stage fades in, it does not snap
		v.add_child(nxt)
		# AUTO NEXT STAGE, ON THIS SCREEN (Rudy 2026-12-02: "a check mark box at the bottom... a 3 or 5 second countdown"):
		# a tick box under Next stage. Ticked, the count runs at once (and after every win from then on, it is saved);
		# unticked, it stops. The same switch as Settings > Auto next stage.
		var cd := {"tm": null, "left": 5}
		var stop_count := func():
			if cd.tm != null and is_instance_valid(cd.tm):
				(cd.tm as Timer).queue_free()
			cd.tm = null
			if is_instance_valid(nxt):
				nxt.text = "Next stage"
		var start_count := func():
			if cd.tm != null:
				return
			cd.left = 5
			nxt.text = "Next stage  ·  %d" % int(cd.left)
			var tm := Timer.new()
			tm.wait_time = 1.0
			tm.autostart = true   # it starts when the end screen is in the tree (at once if it already is)
			nxt.add_child(tm)
			cd.tm = tm
			tm.timeout.connect(func():
				cd.left = int(cd.left) - 1
				if int(cd.left) <= 0:
					tm.stop()
					cd.tm = null
					nxt.text = "Next stage"
					nxt.pressed.emit()
				else:
					nxt.text = "Next stage  ·  %d" % int(cd.left))
		var tick := Button.new()   # a box drawn by hand: the theme's check box was nearly invisible on the dark card
		tick.toggle_mode = true
		var tb := StyleBoxEmpty.new()
		tb.content_margin_left = 32
		tb.content_margin_right = 6
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			tick.add_theme_stylebox_override(st, tb)
		tick.custom_minimum_size = Vector2(0, 44)   # (a finger's height: it was 34, overnight UI review 2026-12-05)
		tick.name = "AutoNextTick"
		tick.draw.connect(func():
			var r := Rect2(2.0, tick.size.y * 0.5 - 11.0, 22.0, 22.0)
			if tick.button_pressed:
				tick.draw_style_box(UIKit.box(UIKit.CYAN, Color(0, 0, 0, 0), 5, 0), r)
				var ink := Color(0.03, 0.07, 0.13)
				tick.draw_polyline(PackedVector2Array([r.position + Vector2(5.5, 11.6), r.position + Vector2(9.5, 15.6), r.position + Vector2(16.8, 6.8)]), ink, 2.4, true)
			else:
				tick.draw_style_box(UIKit.box(Color(0, 0, 0, 0), Color(UIKit.CYAN, 0.7), 5, 2), r))
		tick.text = "Auto next stage"
		tick.button_pressed = _auto_next
		tick.focus_mode = Control.FOCUS_NONE
		tick.add_theme_font_size_override("font_size", 13)
		tick.add_theme_color_override("font_color", UIKit.SOFT)
		tick.add_theme_color_override("font_pressed_color", UIKit.TEXT)
		tick.add_theme_color_override("font_hover_color", UIKit.TEXT)
		tick.add_theme_color_override("font_hover_pressed_color", UIKit.TEXT)
		tick.toggled.connect(func(on: bool):
			tick.queue_redraw()
			_auto_next = on
			_write_save({"auto_next": on})
			Sfx.play("tap")
			if on:
				start_count.call()
			else:
				stop_count.call())
		var tick_row := CenterContainer.new()
		tick_row.add_child(tick)
		if _auto_open():   # only once AUTO is open (first-hour audit: a new player does not need it on stage 1-3)
			v.add_child(tick_row)
			if _auto_next:
				start_count.call()
		else:
			tick_row.free()
	if not loss_fix.is_empty():   # THE LOSS POINTS AT THE FIX: the gold button opens the Heroes page on the hero on duty (Retry turns dark)
		var up := UIKit.gold_button(String(loss_fix.button), 17)
		up.custom_minimum_size = Vector2(0, 46)
		var fix_hero := String(loss_fix.hero)
		var fix_page := int(loss_fix.get("page", 0))   # (1 = the Base tab: an empty slot to build on)
		var fix_slot := int(loss_fix.get("slot", -1))   # (that empty pod, picked on arrival: base_tab.gd)
		up.pressed.connect(func():
			if not _end_panel.visible:
				return
			get_tree().root.set_meta("gear_page", fix_page)
			if fix_slot >= 0:
				get_tree().root.set_meta("base_slot", fix_slot)
			get_tree().root.set_meta("gear_hero", fix_hero)
			UIKit.to_tab(self, "NavGear"))
		v.add_child(up)
	if run_mode:   # an Expedition fight ends on the map, never on Next stage / Play again
		var cont := UIKit.gold_button("Continue" if not Runs.over(_run) else "See the run", 17)
		cont.custom_minimum_size = Vector2(0, 50)
		cont.pressed.connect(func(): UIKit.go(self, "res://run_map.tscn"))
		v.add_child(cont)
		_end_place(p, v, dim, obj_rows, dmg_block, won)
		return
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	var again := UIKit.teal_button("Retry" if not won else "Play again") if has_next or won or not loss_fix.is_empty() else UIKit.gold_button("Retry", 16)   # one gold button a screen: Next stage, else the hero's fix after a loss, else Retry, else Home
	again.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	again.custom_minimum_size = Vector2(0, 44)
	again.pressed.connect(func():
		if Energy.try_play(_end_sheet_host(), elite, stage):
			_start_stage()
			_undim(1.0, 0.3))
	brow.add_child(again)
	var home := UIKit.ghost_button(_leave_word(), 14) if has_next or not won else UIKit.gold_button(_leave_word(), 16)
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.custom_minimum_size = Vector2(0, 44)
	home.pressed.connect(_leave_fight)   # (a mode fight goes back to its own page: ModePage, 2026-12-07)
	brow.add_child(home)
	v.add_child(brow)
	_end_place(p, v, dim, obj_rows, dmg_block, won)

# LEAVING A FIGHT (Home on the end card, Leave in the pause menu): a mode fight goes back to its mode's own page
# (mode_page.gd: Today's Mission, Horde, Boss Rush, the Weekly Event, Ranks, Element Trials; SETTLED-2026-12-07.md),
# everything else to Home as before
# (by its scene path and the root meta "mode_page", not the ModePage class: battle.gd must not pull the menu scripts in)
func _leave_page() -> String:   # the mode page this fight goes back to ("" = Home)
	if run_mode or _preview:
		return ""
	return "horde" if horde else ("bossrush" if boss_rush else ("mission" if daily else ("event" if event_run else ("ranks" if promo >= 0 else ("trials" if not etrial.is_empty() else "")))))

# the button's word: "Back" when it goes to the mode's page (review 2026-12-07: "Home" took him to the mode page)
func _leave_word() -> String:
	return "Home" if _leave_page() == "" else "Back"

func _leave_fight() -> void:
	var back := _leave_page()
	if back != "":
		get_tree().root.set_meta("mode_page", back)
		if back == "trials":   # (back on the element just fought, not the one of the hero on duty again)
			get_tree().root.set_meta("mode_page_el", String(etrial.get("el", "")))
		UIKit.go(self, "res://mode_page.tscn")
	else:
		UIKit.go(self, "res://hub.tscn")

# The end card goes on the screen: long lines wrap inside it, and on a short phone it gives up what it
# can spare (the star reasons, then the damage list) so the buttons are always on the screen without
# scrolling; a card that is still too tall scrolls above its buttons. Centred, it slides up into place.
func _end_place(p: PanelContainer, v: VBoxContainer, dim: ColorRect, obj_rows: Array, dmg_block: Control, won: bool = false) -> void:
	var w := 350.0
	p.add_child(_padded(v, 8, 4, 4))
	_end_panel.add_child(p)
	_end_panel.visible = true
	var inner: float = w - (p.get_combined_minimum_size().x - v.get_combined_minimum_size().x)
	for c in v.get_children():   # a reward line longer than the card wraps instead of widening it
		if c is Label and c.get_combined_minimum_size().x > inner:
			c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c.custom_minimum_size.x = inner
			c.size.x = inner
	var room: float = FIELD_H - 24.0 - _safe_bot
	if p.get_combined_minimum_size().y > room:
		for r in obj_rows:
			v.remove_child(r)
			r.queue_free()
	if p.get_combined_minimum_size().y > room and is_instance_valid(dmg_block) and dmg_block.get_parent() == v:
		v.remove_child(dmg_block)
		dmg_block.queue_free()
	var h: float = p.get_combined_minimum_size().y
	if h > room:   # the last resort: everything above the buttons scrolls
		var n := v.get_child_count()
		var pad_h: float = h - v.get_combined_minimum_size().y   # the panel's own edges, measured before anything moves
		var keep: Array = []   # the buttons: the last one, or the gold one with the row under it
		for i in range(n - 1, -1, -1):
			var c: Node = v.get_child(i)
			if c is Button or c is HBoxContainer:
				keep.push_front(c)
			else:
				break
		var keep_h := 0.0
		for c in keep:
			keep_h += (c as Control).get_combined_minimum_size().y + 9.0
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 9)
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for c in v.get_children():
			if not keep.has(c):
				v.remove_child(c)
				body.add_child(c)
		var sc := KineticScroll.new()   # the house list (motion phase 3)
		sc.custom_minimum_size = Vector2(0, maxf(room - keep_h - pad_h - 4.0, 120.0))
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.set_content(body)
		v.add_child(sc)
		v.move_child(sc, 0)
		h = room
	p.size = Vector2(w, h)
	var top: float = maxf(12.0, (FIELD_H - _safe_bot - h) * 0.46)
	# A WIN: the hero's showcase pose stands behind the card, head and shoulders over its top edge. The card
	# moves down (nearer the thumb) to give him up to WIN_POSE_ROOM over it, never lower than 12 px off the
	# bottom; with less than WIN_POSE_MIN of room (a tall card on a short phone) there is no pose
	var pose_room := 0.0
	if won and _win_pose != null and v.get_child_count() > 0 and not (v.get_child(0) is KineticScroll):
		var lim: float = HUD_H + WIN_POSE_TOP
		var low: float = maxf(top, FIELD_H - _safe_bot - 12.0 - h)
		var t2: float = clampf(lim + WIN_POSE_ROOM, top, low)
		if t2 - lim >= WIN_POSE_MIN:   # the card moves only when he will show; else it keeps its centred place
			top = t2
			pose_room = minf(t2 - lim, WIN_POSE_ROOM)
	p.position = Vector2(FIELD_W * 0.5 - p.size.x * 0.5, top)   # (centred on its real width)
	if pose_room > 0.0:
		_win_pose_show(p, top, pose_room)
	# the fight dims and the card slides up into place
	dim.modulate.a = 0.0
	dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.2)
	p.modulate.a = 0.0
	p.position.y += 30.0
	var pt := p.create_tween().set_parallel(true)
	pt.tween_property(p, "modulate:a", 1.0, 0.25)
	pt.tween_property(p, "position:y", p.position.y - 30.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# ... and what is on it arrives row by row (loot, objectives, damage, buttons) instead of all at once
	# (motion pass 2026-12-02; a fade only, safe inside the container and the scroller)
	var rows_box: Node = v
	if v.get_child_count() > 0 and v.get_child(0) is KineticScroll and (v.get_child(0) as KineticScroll).content != null:
		UIKit.fade_rows((v.get_child(0) as KineticScroll).content, 0.05)
	UIKit.fade_rows(rows_box, 0.05)

# ------------------------------------------------------------------ THE WIN POSE (2026-12-04)
# On a win his showcase pose (Luna's, PilotRig.pose_path: the look he wears, his t3 pose once evolved, a
# skin's own pose) rises from behind the result card and stands over it, cut off by the card's top edge so
# he reads as standing behind it. No text, nothing over the card. One spring each for the rise and the fade
# (MOTION-STANDARD.md: POP for a short proud settle, FADE). The texture is loaded at the stage start.
const WIN_POSE_TOP := 30.0     # his head stays this far under the HUD's bar (its LV line sits just below HUD_H)
const WIN_POSE_ROOM := 200.0   # the most room he is given over the card
const WIN_POSE_MIN := 96.0     # less than this over the card: no pose (a head alone, squeezed, looks wrong)
const WIN_POSE_SHOW := 0.72    # the share of his figure (head to soles) seen over the card: head, chest and weapon
const WIN_POSE_HEAD := 0.12    # the share of the room left over his head (the POP spring's soft overshoot uses it)
const WIN_POSE_WAIT := 0.18    # he rises once the card has nearly arrived (seconds)
var _win_pose: Texture2D = null
var _win_pose_path := "~"

func _win_pose_warm() -> void:
	var pp := "" if _preview else PilotRig.pose_path()
	if pp == _win_pose_path:
		return
	_win_pose_path = pp
	_win_pose = load(pp) as Texture2D if pp != "" else null

func _win_pose_show(card: Control, card_top: float, room: float) -> void:
	var tex := _win_pose
	var span := HeroFeet.span(_win_pose_path)
	var vis: float = room * (1.0 - WIN_POSE_HEAD)   # what shows of him over the card's edge
	var canvas_h: float = (vis / WIN_POSE_SHOW) / maxf(span.y - span.x, 0.05)
	var cw: float = canvas_h * tex.get_width() / float(tex.get_height())
	if cw > FIELD_W - 16.0:   # a wide pose (a long weapon held out) never runs off the screen's sides
		canvas_h *= (FIELD_W - 16.0) / cw
		cw = FIELD_W - 16.0
	var clip := Control.new()   # the card's top edge cuts him off: nothing of him is ever drawn over the card
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.position = Vector2(0.0, card_top - room)
	clip.size = Vector2(FIELD_W, room)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.size = Vector2(cw, canvas_h)
	var rest_y: float = room * WIN_POSE_HEAD - span.x * canvas_h   # the top of his head WIN_POSE_HEAD under the room's top
	tr.position = Vector2(FIELD_W * 0.5 - cw * 0.5, room + 6.0)   # waiting out of sight, under the card's edge
	tr.modulate = Color(PilotRig.LIFT, 0.0)   # lit as on the Heroes page
	clip.add_child(tr)
	_end_panel.add_child(clip)
	_end_panel.move_child(clip, card.get_index())   # over the dim, behind the card (the old card, freed at the frame end, may still be a child)
	get_tree().create_timer(WIN_POSE_WAIT).timeout.connect(func() -> void:
		if not is_instance_valid(tr) or not _end_panel.visible:
			return
		var mo := UIKit.mo()   # (the Motion autoload, through UIKit: battle.gd also compiles in --script test runs)
		if mo == null:
			tr.position.y = rest_y
			tr.modulate.a = 1.0
			return
		mo.to(tr, "position:y", rest_y, UIKit.MotionT.POP)
		mo.to(tr, "modulate:a", 1.0, UIKit.MotionT.FADE))

# the loot tiles in centred rows: five big ones a row, or seven small ones when a lucky stage drops a lot
func _loot_rows(src: Control) -> Control:
	var tiles: Array = src.get_children()
	var small: bool = tiles.size() > 10
	var per: int = 7 if small else 5
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	var row: HBoxContainer = null
	for i in tiles.size():
		if i % per == 0:
			row = HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 5)
			box.add_child(row)
		var t: Control = tiles[i]
		src.remove_child(t)
		if small:
			var pic: Control = t.get_child(0).get_child(0)
			pic.custom_minimum_size = Vector2(32, 28)
		row.add_child(t)
	return box

# THE PLANET AT THE TOP OF THE CAMPAIGN SKY (Backdrop.draw_crown): only in a Campaign fight (an Expedition, a trial,
# Horde, Boss Rush and the Try window keep their own sky). Its lowest point sits just under the top bar's shade (the
# first capture with it AT the shade's end showed nothing: the shade hid it), still above the highest the hero can fly
# (_drag_by: y 110) and above the card row where it reaches the sides. Its rim glows faintly in the planet's colour.
const CROWN_RIM := HUD_H + 30.0
var _crown: Texture2D = null
var _crown_for := "-"

func _crown_tex() -> Texture2D:
	if _is_trial() or horde or _preview:
		return null
	var key: String = String(StageData.sector(_cstage()).get("bg", ""))
	if key != _crown_for:   # looked up once a planet, not every frame
		_crown_for = key
		_crown = Backdrop.crown(key) if key != "" else null
	return _crown

# ------------------------------------------------------------------ drawing

func _draw() -> void:
	var fsize := Vector2(FIELD_W, FIELD_H)
	var sec := StageData.sector(_cstage())
	draw_rect(Rect2(Vector2(0, -_safe_top - 20.0), get_viewport_rect().size + Vector2(0, 40.0)), sec.sky_bot)
	if sec.has("bg"):
		Backdrop.draw_world(self, fsize, FIELD_H, String(sec.bg), _stars, time_alive, soldier_pos.x / FIELD_W - 0.5, 1.0, true)   # calm: the sky's floaters stay scenery (first-hour audit)
	else:
		Backdrop.draw_sky_palette(self, fsize, _stars, time_alive, sec.sky_top, sec.sky_bot, sec.glow, soldier_pos.x / FIELD_W - 0.5)
		Backdrop.draw_horizon(self, fsize, BASE_Y, elite, _city, time_alive, sec.rim)
	Backdrop.draw_crown(self, _crown_tex(), FIELD_W, CROWN_RIM, String(sec.get("bg", "")))   # a Campaign fight: the enemies' planet at the top of the sky, behind everything (REVIEW-fight-top.md)
	_sp_draw_dim()   # SET-PIECES: the hush dims the sky (the base, the bugs and the hero stay lit)
	Backdrop.draw_base_shade(self, Vector2(FIELD_W * 0.5, BASE_Y), DOME_RX, DOME_RY)
	Backdrop.draw_force_field(self, Vector2(FIELD_W * 0.5, BASE_Y), DOME_RX, DOME_RY, clampf(shield / shield_max, 0.0, 1.0), clampf(hull / hull_max, 0.0, 1.0), time_alive, elite, hit_t, _p2.get("dome_shell"), _theme_col)   # a whole theme fielded: the shield in its colour (Base.THEMES)
	_mx.draw_crack(self, Vector2(FIELD_W * 0.5, BASE_Y), DOME_RX, DOME_RY, clampf(shield / shield_max, 0.0, 1.0), hit_t)   # the shell cracks as the shield goes
	_draw_core_base()
	_draw_pulse()
	_draw_lava_pools()   # (the burning ground lies under the lanes, hazard circles, gems and every shot: 2026-12-03)
	_draw_fire_patches()   # burning patches under the bugs (dev209)
	_draw_lanes()   # a runner is coming down this lane
	_draw_strikes()   # the planet's hazard about to land
	if STYLES:
		_lob_shadows()   # ENEMY STYLES: where the Spitters' lobs will land (under the hero)
	_draw_spots()   # SPOTTERS: the target circles on the ground (under the hero)
	_sp_draw_ground()   # SET-PIECES: the ring's gap, the meteor lanes' circles
	# gems
	for g in gems:
		var c: Color = StageData.GEM_COLORS[g.tier] if not g.get("coin", false) else Color(1.0, 0.82, 0.3)
		var p: Vector2 = g.pos
		var r: float = 4.0 + g.tier * 1.2
		var blink: float = 1.0 if g.life > 2.0 else (0.4 + 0.6 * absf(sin(g.life * 10.0)))
		if g.has("part"):
			_draw_part_pickup(p, String(g.part), blink)
			continue
		if g.get("coin", false):
			# Luna's coin, flipping as it falls
			var ctx: Texture2D = _tex["ui_coin"]
			var cs: float = 14.0 / ctx.get_width()
			draw_set_transform(p, 0.0, Vector2(cs * (0.35 + 0.65 * absf(cos(time_alive * 5.0 + p.x))), cs))
			draw_texture_rect(ctx, Rect2(-ctx.get_size() * 0.5, ctx.get_size()), false, Color(1, 1, 1, blink))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		# no ring any more (Rudy, dev209): the gem itself, a thin dark edge so it still shows on blue
		# worlds, and a little glitter, so it never looks like a round enemy shot
		if g.get("pull", false):
			# flying to the pilot: a short fading streak behind it
			var back: Vector2 = (p - soldier_pos).normalized() * (10.0 + 3.0 * g.tier)
			draw_line(p + back, p, Color(c, 0.0), r * 1.2)   # (no AA: a feathered line breaks the batch; 2026-12-02 perf audit)
			draw_line(p + back * 0.6, p, Color(c, 0.45), r * 0.9)
		# Luna's gem, turning slowly (a squeeze across its width) and bobbing
		var gtx: Texture2D = _gem_tex[int(g.tier)]
		var gs: float = r * 4.2 / maxf(gtx.get_width(), gtx.get_height())
		var spin: float = 0.75 + 0.25 * cos(time_alive * 3.0 + p.x * 0.05)
		draw_set_transform(p + Vector2(0, sin(time_alive * 4.0 + p.x) * 1.2), 0.0, Vector2(gs * spin * 1.18, gs * 1.18))
		draw_texture_rect(gtx, Rect2(-gtx.get_size() * 0.5, gtx.get_size()), false, Color(0, 0, 0, 0.55 * blink))   # dark edge
		draw_set_transform(p + Vector2(0, sin(time_alive * 4.0 + p.x) * 1.2), 0.0, Vector2(gs * spin, gs))
		draw_texture_rect(gtx, Rect2(-gtx.get_size() * 0.5, gtx.get_size()), false, Color(1, 1, 1, blink))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# glitter: two tiny four-point sparkles that wink in turn round the gem
		for si in 2:
			var tw: float = maxf(0.0, sin(time_alive * 3.1 + p.x * 0.21 + si * PI))
			if tw > 0.4:
				var sk: float = (tw - 0.4) / 0.6
				var sp: Vector2 = p + Vector2(r * (1.7 if si == 0 else -1.5), -r * (1.3 if si == 0 else -0.9))
				var sl: float = r * 0.9 * sk
				_glint(sp - Vector2(sl, 0), sp + Vector2(sl, 0), Color(c.lightened(0.6), 0.9 * sk * blink))
				_glint(sp - Vector2(0, sl), sp + Vector2(0, sl), Color(c.lightened(0.6), 0.9 * sk * blink))
		var gl: float = maxf(0.0, sin(time_alive * 2.2 + p.x * 0.37))
		if gl > 0.85:
			var k: float = (gl - 0.85) / 0.15
			_glint(p + Vector2(-r * 1.4 * k, -r * 0.6), p + Vector2(r * 1.4 * k, -r * 0.6), Color(1, 1, 1, 0.9 * k * blink))
			_glint(p + Vector2(0, -r * 0.6 - r * 1.4 * k), p + Vector2(0, -r * 0.6 + r * 1.4 * k), Color(1, 1, 1, 0.9 * k * blink))
	_glints_out()   # (the gems' glitter, drawn after all the gems: one draw call, not one a gem)
	_draw_drone()
	_draw_support()
	_draw_guard()
	# pilot
	var bob: float = sin(time_alive * 4.0) * 2.5
	var pose := _current_pose()
	draw_set_transform(soldier_pos + Vector2(0, 38), 0.0, Vector2(1.3, 0.4))
	Backdrop.dot(self, Vector2.ZERO, 14, Color(0.2, 0.85, 1.0, 0.08))
	if magnet_level > 0:
		draw_set_transform(soldier_pos, 0.0, Vector2.ONE)
		draw_arc(Vector2.ZERO, minf(magnet_radius, 900.0), 0.0, TAU, 48, Color(0.29, 0.66, 1.0, 0.10), 1.5, true)
	# after a hit he pulses softly (no on/off blink), easing back to solid at the end
	var pilot_a: float = 1.0
	if inv_t > 0.0:
		pilot_a = lerpf(1.0, 0.55 + 0.45 * absf(cos(time_alive * PI * 4.0)), smoothstep(0.0, 0.3, inv_t))
	var turn: float = clampf(absf(facing_s), 0.15, 1.0) if pose.begins_with("aim") else 1.0
	if not _rig_view:
		PilotSprite.draw(self, soldier_pos + Vector2(0, bob), PILOT_HEIGHT, pose, _flipped(pose), -draw_bank * 0.6, time_alive,
			clampf(1.0 - vy_smooth / 260.0, 0.35, 1.9), clampf(draw_bank * 5.0, -1.0, 1.0), smoothstep(0.3, 1.0, gun_recoil), anim.mix(), turn, pilot_a)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# bullets
	for bl in bullets:
		if bl.col == "tracer":
			continue   # turret tracers are drawn on the light layer
		var dir: Vector2 = bl.vel.normalized()
		var purple: bool = bl.col == "purple"
		if not purple:
			continue   # the pilot's bolts are Luna's energy bolt, drawn on the light layer
		draw_line(bl.pos - dir * 10.0, bl.pos + dir * 4.0, Color(0.71, 0.55, 1.0, 0.5), 5.0, true)
		draw_line(bl.pos - dir * 10.0, bl.pos + dir * 4.0, Color(0.95, 0.9, 1.0), 2.0, true)
	# Rapid Pulse: the muzzle stays hot between shots
	if fire_rate_mult > 1.01:
		var heat: float = clampf((fire_rate_mult - 1.0) / 0.5, 0.0, 1.0)
		Backdrop.dot(self, _muzzle_at(-2), 3.0 + 4.0 * heat, Color(1.0, 0.75, 0.5, 0.25 + 0.35 * heat))
	_thorn_draw_walls()   # the Thornwing's walls of poison (THORNWING block)
	_draw_poison()
	_draw_special_solid()
	# enemies
	if _tough_glow:   # TOUGHER BUGS GLOW RED: every red light first, in one batch, under every body (_draw_tough_glows)
		_draw_tough_glows()
	_rush_warns = 0   # ENEMY STYLES: the drawn rush warnings of this frame (RUSH_WARN_MAX)
	for e in enemies:
		_draw_enemy(e)
	_sp_draw_line()   # SET-PIECES: the firing line's lock-on lines and beams, over the bugs
	for o in _sp_objs:   # the ink tentacle wraps ROUND its bug (its middle is empty) and the magnet mine is thrown onto the bugs: both over them
		if String(o.kind) == "hk_tent" or String(o.kind) == "hk_mine":
			_hk_sp_solid(o, true)
	_draw_fx7_solid()   # Luna s War Machine missiles (job 7), over the bugs
	_draw_shards()
	_hevo_draw()    # rods, hunters, the beam, the flak wall, the wake (they were called from the HUD layer and never drew)
	_hevo_draw2()
	_hevo_draw3()
	_hevo_draw4()
	for r in rings:
		var k: float = 1.0 - r.life / r.max
		draw_arc(r.pos, r.r * k, 0.0, TAU, 20, Color(r.col, (1.0 - k) * 0.7), 2.0, true)
	for s in sparks:
		if s.has("pic") or s.has("deb"):   # a death spark / boss debris with Luna s picture: drawn on the light layer (_draw_death_pops, _draw_boss_fx)
			continue
		Backdrop.dot(self, s.pos, 2.0, Color(s.col, clampf(s.life * 2.5, 0.0, 1.0)))
	for f in (floaters if not picking else []):
		var big: bool = f.get("big", false)
		var fx0: float = f.pos.x + (-40.0 if big else -14.0)
		if String(f.text).length() > 4:   # a sentence stays on screen (the x1.5 tip ran off the right edge, Rudy 2026-12-02)
			var tw: float = (title_font if big else hud_font).get_string_size(f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18 if big else 14).x
			fx0 = clampf(fx0, 8.0, FIELD_W - tw - 8.0)
		draw_string(title_font if big else hud_font, Vector2(fx0, f.pos.y), f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18 if big else 14, Color(f.col, clampf(f.life * 1.5, 0.0, 1.0)))
	_hc.queue_redraw()   # the top bar lives on its own layer above the pilot (_hc)
	_eb_layer.queue_redraw()
	_fx.queue_redraw()

# the gems' glitter lines are noted while the gems are drawn and put on screen together after them
# (performance pass 2026-11-30: a line between two gem pictures split the gems into a draw call each)
var _glint_pts := PackedVector2Array()
var _glint_cols := PackedColorArray()

func _glint(a: Vector2, b: Vector2, col: Color) -> void:
	_glint_pts.append(a)
	_glint_pts.append(b)
	_glint_cols.append(col)

func _glints_out() -> void:
	for i in _glint_cols.size():
		draw_line(_glint_pts[i * 2], _glint_pts[i * 2 + 1], _glint_cols[i], 1.0)   # (no AA on these thin glints: one batch, 2026-12-02 perf audit)
	_glint_pts.clear()
	_glint_cols.clear()

# an enemy shot from Luna s effects pack 2: painted flying UP its picture, turned to the way it flies;
# `anchor` = how far down the picture the shot s middle sits; `flip` = the picture s bottom leads
# THE ENEMY SHOTS (2026-12-03, REVIEW-gameplay-polish.md): drawn on their own layer (_eb_layer, a child after the hero
# and before the light layer), so a shot is above the bugs, the burning ground and the hero, and under the light
# layer and the HUD. Before, the bugs, Ember's fire and the hero himself hid a glob in the last metres before it hit.
func _draw_eb_layer() -> void:
	_cv = _eb_layer
	_draw_enemy_shots(_eb_layer)
	_cv = self

func _draw_enemy_shots(c: CanvasItem) -> void:
	for eb in enemy_bullets:
		if eb.get("kind", "") == "lob":   # ENEMY STYLES: a Spitter's goo in an arc, over its shadow
			_lob_draw(c, eb)
			continue
		if eb.get("kind", "") == "msl":   # HOMING MISSILES: a little Dart
			_msl_draw(c, eb)
			continue
		if eb.get("kind", "") == "spine":   # the Thornwing's venom spine (THORNWING block)
			_thorn_draw_spine(c, eb)
			continue
		if eb.get("kind", "") == "bossgoo":
			if _p2.has("shot_bossgoo"):
				_p2_shot(c, "shot_bossgoo", eb, 24.0, 0.34)
				continue
			# the Hive Mother's own goo: bigger and brighter than a Spitter's, with a hard white rim (it cannot be shot down)
			var bd: Vector2 = eb.vel.normalized()
			c.draw_line(eb.pos - bd * 18.0, eb.pos, Color(1.0, 0.35, 0.8, 0.3), 7.0, true)
			Backdrop.dot(c, eb.pos, 7.5, Color(0.85, 0.2, 0.7, 0.95))
			Backdrop.dot(c, eb.pos, 3.5, Color(1.0, 0.85, 0.95))
			c.draw_arc(eb.pos, 8.5 + 1.0 * sin(time_alive * 14.0 + float(eb.ph)), 0.0, TAU, 18, Color(1, 1, 1, 0.75), 1.4, true)
			continue
		if eb.get("kind", "") == "poison":
			if _p2.has("shot_poison"):   # (her glob sits at the BOTTOM of the picture with the mist rising off it: the bottom leads)
				_p2_shot(c, "shot_poison", eb, 30.0, 0.74, true)
				continue
			# the Hive Mother's poison glob: a big green drop with a bubbling skin and a trail
			var pd: Vector2 = eb.vel.normalized()
			var pw: float = 1.0 + 0.12 * sin(time_alive * 12.0 + float(eb.ph))
			c.draw_line(eb.pos - pd * 22.0, eb.pos, Color(0.4, 1.0, 0.3, 0.3), 9.0, true)
			Backdrop.dot(c, eb.pos, 10.0 * pw, Color(0.25, 0.75, 0.2, 0.9))
			Backdrop.dot(c, eb.pos + Vector2(-2.5, -3.0), 4.0, Color(0.75, 1.0, 0.55, 0.9))
			c.draw_arc(eb.pos, 12.5 * pw, 0.0, TAU, 20, Color(0.6, 1.0, 0.4, 0.6), 1.5, true)
			continue
		if eb.get("kind", "") == "lava":
			if _p2.has("shot_lava"):
				_p2_shot(c, "shot_lava", eb, 19.0, 0.42)
				continue
			# a Spitfire's lava glob (2026-11-10): a white-hot drop with an orange skin and a short trail
			var ld: Vector2 = eb.vel.normalized()
			c.draw_line(eb.pos - ld * 16.0, eb.pos, Color(1.0, 0.45, 0.1, 0.35), 6.0, true)
			Backdrop.dot(c, eb.pos, 6.5 + 0.8 * sin(time_alive * 16.0 + float(eb.ph)), Color(1.0, 0.42, 0.1, 0.85))
			Backdrop.dot(c, eb.pos + ld * 1.5, 3.4, Color(1.0, 0.92, 0.6))
			continue
		if eb.get("kind", "") == "laser":
			if _bfx_shot("laser", eb):   # Luna s bar of red light (fx/boss/laser.png), on the light layer
				continue
			# a Gunner's shot (2026-11-26): a short straight red dart with a pale pink-white middle, no
			# wobble (a machine's shot); a boss's is longer with a hard pale head (it cannot be shot down)
			var zd: Vector2 = eb.vel.normalized()
			var zl: float = 1.6 if eb.get("boss", false) else 1.0
			c.draw_line(eb.pos - zd * 15.0 * zl, eb.pos + zd * 6.0 * zl, Color(1.0, 0.16, 0.24, 0.35), 5.5 + zl, true)
			c.draw_line(eb.pos - zd * 12.0 * zl, eb.pos + zd * 6.0 * zl, Color(1.0, 0.16, 0.24), 2.6 + 0.6 * zl, true)
			c.draw_line(eb.pos - zd * 6.0 * zl, eb.pos + zd * 5.0 * zl, Color(1.0, 0.88, 0.9), 1.2, true)
			if eb.get("boss", false):
				var zn := Vector2(-zd.y, zd.x)
				var ztip: Vector2 = eb.pos + zd * 6.0 * zl
				c.draw_colored_polygon(PackedVector2Array([ztip + zd * 9.0, ztip + zn * 5.5, ztip - zd * 6.0, ztip - zn * 5.5]), Color(1.0, 0.9, 0.92))
				c.draw_polyline(PackedVector2Array([ztip + zd * 9.0, ztip + zn * 5.5, ztip - zd * 6.0, ztip - zn * 5.5, ztip + zd * 9.0]), Color(1.0, 0.16, 0.24, 0.95), 1.4, true)
			continue
		if eb.get("kind", "") == "crescent":
			_draw_crescent(eb.pos, Vector2(eb.vel).normalized(), 1.0)
			continue
		if eb.get("kind", "") == "orb":
			_draw_orb(eb.pos, ORB_BIG_R if eb.get("big", false) else ORB_R, float(eb.ph), 1.0)
			continue
		if eb.get("kind", "") == "arc":
			if _bfx_shot("arc", eb):   # Luna s bolt (fx/boss/arc.png)
				continue
			# an Arc Caster's bolt (2026-11-26): a short yellow-white lightning dart, three kinks that
			# jitter as it flies; a boss's is longer with a hard white-hot head (it cannot be shot down)
			var ad: Vector2 = eb.vel.normalized()
			var an := Vector2(-ad.y, ad.x)
			var al: float = 1.6 if eb.get("boss", false) else 1.0
			var aj: float = 1.0 if fmod(time_alive * 14.0 + float(eb.ph), 2.0) < 1.0 else -1.0
			var apts := PackedVector2Array([eb.pos - ad * 17.0 * al, eb.pos - ad * 10.0 * al + an * 4.0 * aj, eb.pos - ad * 4.0 * al - an * 4.0 * aj, eb.pos + ad * 3.0 * al + an * 2.5 * aj, eb.pos + ad * 8.0 * al])
			c.draw_polyline(apts, Color(1.0, 0.91, 0.23, 0.35), 5.5 + al, true)
			c.draw_polyline(apts, Color(1.0, 0.91, 0.23), 2.6 + 0.6 * al, true)
			c.draw_polyline(apts, Color(1.0, 0.99, 0.91), 1.2, true)
			if eb.get("boss", false):
				var atip: Vector2 = eb.pos + ad * 8.0 * al
				c.draw_colored_polygon(PackedVector2Array([atip + ad * 8.0, atip + an * 5.5, atip - ad * 6.0, atip - an * 5.5]), Color(1.0, 0.99, 0.88))
				c.draw_polyline(PackedVector2Array([atip + ad * 8.0, atip + an * 5.5, atip - ad * 6.0, atip - an * 5.5, atip + ad * 8.0]), Color(1.0, 0.91, 0.23, 0.95), 1.4, true)
			continue
		if eb.get("kind", "") == "shard":
			if _bfx_shot("shard", eb):   # Luna s splinter of crystal light (fx/boss/shard.png)
				continue
			# a Lancer's shard (2026-11-26): a thin violet splinter with a white-pink point and a pink tail,
			# flying straight; a boss's is longer (it cannot be shot down)
			var sd: Vector2 = eb.vel.normalized()
			var sl: float = 1.7 if eb.get("boss", false) else 1.0
			c.draw_line(eb.pos - sd * 16.0 * sl, eb.pos + sd * 3.0, Color(1.0, 0.27, 0.78, 0.35), 5.0 + sl, true)
			c.draw_line(eb.pos - sd * 9.0 * sl, eb.pos + sd * 6.0 * sl, Color(0.65, 0.3, 1.0), 2.4 + 0.8 * sl, true)
			c.draw_line(eb.pos - sd * 2.0, eb.pos + sd * 7.0 * sl, Color(1.0, 0.88, 0.97), 1.6, true)
			if eb.get("boss", false):
				# a hard white-pink crystal point at its head in place of the plain circle (it still reads as "cannot be shot down")
				var sn := Vector2(-sd.y, sd.x)
				var tip: Vector2 = eb.pos + sd * 5.0
				c.draw_colored_polygon(PackedVector2Array([tip + sd * 9.0, tip + sn * 5.5, tip - sd * 6.0, tip - sn * 5.5]), Color(1.0, 0.8, 0.96))
				c.draw_polyline(PackedVector2Array([tip + sd * 9.0, tip + sn * 5.5, tip - sd * 6.0, tip - sn * 5.5, tip + sd * 9.0]), Color(1, 1, 1, 0.9), 1.2, true)
			continue
		if eb.get("kind", "") == "rivet":
			if _p2.has("shot_rivet"):
				_p2_shot(c, "shot_rivet", eb, 13.0, 0.3, false, 0.0)
				continue
			# a Rivet Gun's rivet (dev198): a short steel dart with a cyan tail, flying straight
			var rd: Vector2 = eb.vel.normalized()
			c.draw_line(eb.pos - rd * 14.0, eb.pos + rd * 4.0, Color(0.3, 0.9, 1.0, 0.35), 5.0, true)
			c.draw_line(eb.pos - rd * 10.0, eb.pos + rd * 5.0, Color(0.8, 0.85, 0.9), 2.5, true)
			Backdrop.dot(c, eb.pos + rd * 5.0, 2.2, Color(0.6, 1.0, 1.0))
			continue
		if eb.get("kind", "") == "goo":
			# Luna's goo glob (it travels toward the top of its picture), wobbling as it flies
			var gd: Vector2 = eb.vel.normalized()
			var wob: float = sin(time_alive * 14.0 + float(eb.ph))
			var gt: Texture2D = _tex["goo"]
			var gh := 22.0
			var gw: float = gh * gt.get_width() / gt.get_height()
			c.draw_set_transform(eb.pos, gd.angle() + PI / 2.0, Vector2(1.0 - 0.08 * wob, 1.0 + 0.08 * wob))
			c.draw_texture_rect(gt, Rect2(-gw * 0.5, -gh * 0.3, gw, gh), false)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			Backdrop.dot(c, eb.pos, 5, Color(1.0, 0.2, 0.6, 0.5))
			Backdrop.dot(c, eb.pos, 2.5, Color(1.0, 0.8, 0.9))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _p2_shot(c: CanvasItem, name: String, eb: Dictionary, w: float, anchor: float, flip: bool = false, wobble: float = 0.07) -> void:
	var t: Texture2D = _p2[name]
	var h: float = w * t.get_height() / t.get_width()
	var wob: float = wobble * sin(time_alive * 14.0 + float(eb.get("ph", 0.0)))
	c.draw_set_transform(eb.pos, Vector2(eb.vel).angle() + (-PI / 2.0 if flip else PI / 2.0), Vector2(1.0 - wob, 1.0 + wob))
	c.draw_texture_rect(t, Rect2(-w * 0.5, -h * anchor, w, h), false)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# TOUGHER BUGS GLOW RED: is this fight one where every bug is tougher than usual? An Elite stage, or in an
# Expedition an elite fight, a Champion stop or an Enraged pack (Runs.raged).
func _tough_fight() -> bool:
	if _preview:
		return false
	if elite:
		return true
	return run_mode and (_run_kind() == "elite" or _run_kind() == "champ" or (_run_kind() == "fight" and Runs.raged(_run)))

# the red light itself: one soft picture (Backdrop's glow, which batches with its neighbours), pulsing slowly,
# each bug on its own beat (its phase). `drawn` = the size its picture is drawn at.
func _draw_tough_glow(e: Dictionary, drawn: float, a: float) -> void:
	var pulse: float = 0.5 + 0.5 * sin(time_alive * 2.6 + float(e.ph))
	var r: float = drawn * TOUGH_GLOW_R * (1.0 + 0.05 * pulse)
	var half: float = r * (Backdrop.GLOW_PX * 0.5) / (Backdrop.GLOW_PX * 0.5 - 1.0)
	draw_texture_rect(Backdrop._glow(TOUGH_GLOW_KEY), Rect2(e.pos.x - half, e.pos.y - half, half * 2.0, half * 2.0), false,
		Color(TOUGH_GLOW_COL.r, TOUGH_GLOW_COL.g, TOUGH_GLOW_COL.b, (TOUGH_GLOW_A + TOUGH_GLOW_PULSE * pulse) * a))

# all the red lights in one pass before any bug is drawn (fight review 2026-12-03): drawn inside _draw_enemy, each
# light sat between two bugs' pictures and broke the batch (one more draw call a bug), and it tinted the bug drawn
# before it. Here every light is the same picture, so they go out as one batch and each sits under every body.
# The drawn size is worked out as _draw_enemy does it, without the hit flinch (the light stays still on a hit).
# Skipped as there: supply drops, spore pods, and a boss making her entrance (the sky dims over the light) or burst.
func _draw_tough_glows() -> void:
	for e in enemies:
		var et: String = String(e.type)
		if et == "crate" or et == "spore":
			continue
		var a: float = clampf((e.pos.y - 60.0) / 50.0, 0.15, 1.0) if not e.has("enter") else 1.0
		if a <= 0.05:
			continue
		var size: float = float(StageData.ENEMIES[et].size) * 1.35
		if _is_boss(e):
			if e.has("boom") or e.has("enter"):
				continue
			size *= _boss_grow(e)
			if et != "thornwing":
				size *= 0.68 if e.get("mini", false) else 0.9
		if e.get("hatchling", false):
			size *= lerpf(0.6, 1.0, smoothstep(0.2, 1.2, float(e.t)))
		_draw_tough_glow(e, size, a)

func _draw_enemy(e: Dictionary) -> void:
	if e.type == "crate":   # a supply drop
		_draw_crate(e)
		return
	if e.has("lane"):   # SET-PIECES: a meteor (Luna's, from her Ember Crossing painting) and the bugs riding it
		_met_draw(e)
		return
	var def: Dictionary = StageData.ENEMIES[e.type]
	if e.type == "spore":
		if _p2.has("spore_pod"):   # Luna s pod, slowly turning and pulsing, a faint violet light under it
			var sw: float = float(def.size) * 1.75 * (1.0 + 0.07 * sin(e.t * 7.0 + e.ph))
			var fl: float = clampf(1.45 + 1.5 * float(e.get("hit_t", 0.0)) / HIT_FLINCH_T, 1.0, 3.0)
			Backdrop.dot(self, e.pos, sw * 0.62, Color(0.7, 0.35, 1.0, 0.12))
			draw_set_transform(e.pos, e.t * 0.9 + e.ph, Vector2.ONE)
			draw_texture_rect(_p2["spore_pod"], Rect2(-sw * 0.5, -sw * 0.5, sw, sw), false, Color(fl, fl, fl))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		# spore pod (code-drawn until it has art): a glowing purple seed that pulses
		var pr: float = float(def.size) * 0.5 * (1.0 + 0.08 * sin(e.t * 7.0 + e.ph))
		Backdrop.dot(self, e.pos, pr * 2.0, Color(0.7, 0.35, 1.0, 0.14))
		Backdrop.dot(self, e.pos, pr, Color(0.42, 0.16, 0.62))
		Backdrop.dot(self, e.pos + Vector2(-pr * 0.3, -pr * 0.3), pr * 0.45, Color(0.85, 0.6, 1.0, 0.8))
		return
	if e.type == "clutch":   # ENEMY STYLES: a Hive Mother's clutch (her own egg sac, small)
		_clutch_draw(e)
		return
	if e.state == "stop" and (_is_diver(e) or e.has("esc")):   # ENEMY STYLES: a Stinger's faint green flick in its stop (never a red line)
		_sting_draw(e, float(def.size) * 1.35)
	elif e.has("mis"):   # ENEMY STYLES: a Dart's flame flaring at launch, the amber rim of the pod it comes for (never a red line)
		_mis_draw(e, float(def.size) * 1.35, float(e.get("tilt_s", 0.0)))
	elif (_is_diver(e) or e.has("esc")) and (e.state == "aim" or e.state == "dive") and e.has("target") and _rush_of(e) == "lock" and _rush_warn_ok():   # (the red line is the "lock" rush's alone: ENEMY STYLES)
		# the lock-on: a red dashed line to where it will hit, brightening until it dives
		var la: float = clampf(float(e.get("t_state", 0.0)) / 0.6, 0.0, 1.0) if e.state == "aim" else 0.35
		var tgt: Vector2 = e.target
		var seg: Vector2 = tgt - e.pos
		var n := int(seg.length() / 14.0)
		for k in n:
			if k % 2 == 0:
				draw_line(e.pos + seg * (float(k) / n), e.pos + seg * (float(k + 1) / n), Color(1.0, 0.3, 0.3, 0.55 * la), 1.2)
		draw_set_transform(tgt, 0.0, Vector2(1.0, 0.4))
		draw_arc(Vector2.ZERO, 10.0 + 4.0 * sin(time_alive * 10.0), 0.0, TAU, 20, Color(1.0, 0.3, 0.3, 0.7 * la), 1.2, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var size: float = float(def.size) * 1.35 * float(e.get("dscale", 1.0))   # (dscale: a bug riding a meteor, drawn small)
	var is_bs: bool = _is_boss(e)   # asked once a bug a frame (night round 6): its type never changes inside a draw
	if is_bs:
		if _boss_scene_draw(e):   # BOSS ENTRANCE AND DEFEAT: the sky dims behind her entrance; she is gone once she has burst
			return
		size *= _boss_grow(e)   # larger than life while she comes in
	var ang: float = float(e.tilt_s) if e.has("tilt_s") else _enemy_tilt(e)   # (get()'s default was worked out every time)
	var fold: float = float(e.get("fold", 0.0))
	var st_ang: float = (Vector2(e.target) - Vector2(e.pos)).angle() if e.state == "stop" and e.has("target") else e.vel.angle()   # (ENEMY STYLES: a Stinger in a stop stretches toward its next dart, not its twitch)
	# the flinch (dev147): a hit bug shrinks for a tenth of a second and springs back
	var flinch: float = float(e.get("hit_t", 0.0))
	var bright := 1.0
	if flinch > 0.0:
		var fk := sin(clampf(flinch / HIT_FLINCH_T, 0.0, 1.0) * PI)
		size *= 1.0 - 0.16 * fk
		bright = 1.0 + 1.8 * fk   # and it flashes white for the same blink (dev156)
	if e.get("hatchling", false):
		size *= lerpf(0.6, 1.0, smoothstep(0.2, 1.2, float(e.t)))   # grows out of the sac
	var a: float = clampf((e.pos.y - 60.0) / 50.0, 0.15, 1.0) if not e.has("enter") else 1.0   # fades in as it enters (a planet boss making her entrance is solid from the start)
	EnemyRig.tint = _status_tint(e)   # icy blue when slowed or frozen, red-orange when burning (dev209)
	var sac_k := -1.0   # the Spitter's sac / the Rivet Gun's pod: fills over the cycle, empties on the shot
	var warn_k := -1.0   # the spit warning's ring, 0 -> 1 as it closes (-1 = none)
	var warn_col := Color.WHITE
	if e.type == "spitter" or e.type == "rivet" or e.type == "spitfire" or e.type == "lancer" or e.type == "arcer" or e.type == "gunner":
		# the sac swells before it spits and settles right after, on smooth ramps
		var every: float = float(def.fire_every)
		var scol := Color(0.3, 0.9, 1.0) if e.type == "rivet" else (Color(1.0, 0.55, 0.15) if e.type == "spitfire" else (Color(1.0, 0.27, 0.78) if e.type == "lancer" else (Color(1.0, 0.92, 0.3) if e.type == "arcer" else (Color(1.0, 0.16, 0.24) if e.type == "gunner" else Color(0.8, 0.4, 1.0)))))
		sac_k = 1.0 - smoothstep(0.15, every * 0.8, float(e.fire_t))
		var swell: float = maxf(smoothstep(0.8, 0.2, e.fire_t), smoothstep(every - 0.3, every, e.fire_t))
		if swell > 0.01:
			var pulse: float = 0.5 + 0.5 * sin(e.t * 8.0)
			var sac_at: Vector2 = EnemyRig.machine_anchor(String(e.type), "pod", e.pos, size, ang) if EnemyRig.is_machine(String(e.type)) else EnemyRig.anchor("spitter", "sac", e.pos, size, ang)
			Backdrop.dot(self, sac_at, size * 0.16 * (1.0 + 0.4 * pulse * swell), Color(scol, 0.25 * swell))
		# the spit telegraph (dev168, Archero-style fairness): a third of a second before a
		# glob, the sac flashes and a ring closes on the mouth, so you can see it coming and move
		if float(e.fire_t) < SPIT_WARN and e.pos.y > 40.0:
			warn_k = 1.0 - float(e.fire_t) / SPIT_WARN   # (its ring is drawn over the body, below: the body hid half of it)
			warn_col = scol
			bright = maxf(bright, 1.0 + 0.7 * (0.5 + 0.5 * sin(e.t * 40.0)))
	# SMALL BUGS READ ON A DARK SKY (Rudy 2026-12-02: the small ones were dark specks): a soft cool light behind every
	# small enemy, one batched dot (Backdrop.dot), so the silhouette stands out without a new picture
	if size < SMALL_GLOW_AT and not is_bs and a > 0.05:
		Backdrop.dot(self, e.pos, size * 0.95, Color(0.55, 0.8, 1.0, 0.11 * a))
	if e.type == "thornwing":   # the Hive's mini-boss (THORNWING block)
		_thorn_draw(e, size, a, bright)
	elif e.type == "hive_mother":
		EnemyRig.draw_hive_mother(self, e.pos, size * (0.68 if e.get("mini", false) else 0.9), time_alive, float(e.laying), e.hp < e.hp_max * 0.5)
		_draw_boss_warn(e, size)
	elif EnemyRig.is_machine(String(e.type)):
		# the Scrap Belt machines from Luna's pieces (dev198); the bosses a little bigger
		var msz: float = size * ((0.68 if e.get("mini", false) else 0.9) if is_bs else 1.0)
		var mt: float = time_alive
		if e.has("rebuilt") and float(e.t) < REB_GROW * 2.0:   # ENEMY STYLES: a rebuilt Mite grows out of its maker (40% to full), its rotors spinning up
			var gt: float = float(e.t)
			msz *= lerpf(0.4, 1.0, smoothstep(0.0, REB_GROW, gt))
			mt = gt * gt / (4.0 * REB_GROW)   # (the spin's pace grows from nothing to full over 2 x REB_GROW)
		EnemyRig.draw_machine(self, e.type, e.pos, msz, mt, float(e.ph), ang, a, bright, sac_k, float(e.get("ext", 0.0)), float(e.get("laying", 0.0)), float(e.get("stretch_s", 0.0)), e.vel.angle())
		if is_bs:
			e["dsz"] = msz   # where its hands are: _boss_hands
			_draw_boss_warn(e, size)   # the Queens warn before they fire, like the Hive Mother
	elif e.get("hatchling", false) and fold > 0.01:
		# Luna's crumpled hatchling cross-fades into the flying Scout as its wings open
		var ht: Texture2D = _tex["hive_hatchling"]
		var hs: Vector2 = ht.get_size() * (size * 0.75 / ht.get_height())
		draw_set_transform(e.pos, ang, Vector2.ONE)
		draw_texture_rect(ht, Rect2(-hs * 0.5, hs), false, Color(1, 1, 1, a * fold))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		EnemyRig.draw_bug(self, e.type, e.pos, size, time_alive, float(e.ph), ang, fold, 1.0 + float(e.speed) / 150.0, a * (1.0 - fold), float(e.get("stretch_s", 0.0)), st_ang, bright, sac_k)
	else:
		EnemyRig.draw_bug(self, e.type, e.pos, size, time_alive, float(e.ph), ang, fold, 1.0 + float(e.speed) / 150.0, a, float(e.get("stretch_s", 0.0)), st_ang, bright, sac_k)
	EnemyRig.tint = Color.WHITE
	if warn_k >= 0.0:   # the spit telegraph's ring, over the body, closing on the very point the shot leaves from (_muzzle_of at def.size * 1.35, as the shot)
		var mouth := _muzzle_of(e, float(def.size) * 1.35, ang)
		draw_arc(mouth, size * (0.6 - 0.4 * warn_k), 0.0, TAU, 24, Color(warn_col.lerp(Color(1.0, 0.45, 0.6), 0.5), 0.3 + 0.5 * warn_k), 2.0)
	_draw_status(e, size)
	_draw_variant(e, size)
	_draw_runner(e, size)
	_draw_mark(e, size)
	_draw_brains(e, size)   # ENEMY BRAINS: a leader's halo, a daze, a plate, a reticle
	_draw_elem_signs(e, size)
	_draw_weak(e, size)
	if e.hp < e.hp_max and not is_bs:
		var w := size * 0.9
		draw_rect(Rect2(e.pos.x - w * 0.5, e.pos.y - size * 0.6, w, 3), Color(1, 1, 1, 0.15))
		draw_rect(Rect2(e.pos.x - w * 0.5, e.pos.y - size * 0.6, w * clampf(e.hp / e.hp_max, 0.0, 1.0), 3), Color(1.0, 0.5, 0.4))

# ---- death shards (dev147, AAA motion item 26 e): a killed bug breaks into six pieces of
# its own painted body (regions of the body picture), thrown outward, tumbling under
# gravity and fading. No new art: the pieces are cut from the picture at run time.
const HIT_FLINCH_T := 0.12
const SPIT_WARN := 0.35   # seconds before a Spitter spits: the sac flares and a ring closes on its mouth (dev168: see it coming, move)
const SHARD_LIFE := 0.75
var _shards: Array = []
var _shard_atlas := {}   # enemy type -> [Texture2D]: Luna's chunk pieces (enemies/parts/<bug>_chunk_N.png, dev160), else six cuts of the body

func _spawn_shards(e: Dictionary, def: Dictionary) -> void:
	if not ["scout", "drifter", "spitter", "diver", "thornwing", "mite", "hulk", "rivet", "dart", "queen", "cinder", "crust", "spitfire", "comet", "smelter", "caldera", "sliver", "geode", "lancer", "spike", "refractor", "monolith", "mote", "nimbus", "arcer", "flash", "tempest", "stormheart", "probe", "bulwark", "gunner", "lancet", "overseer", "prime"].has(String(e.type)) or _shards.size() > 90:
		return
	if not _shard_atlas.has(e.type):
		var list: Array = []
		for i in 6:   # Luna's painted chunks (shell, leg, wing half, goo...), slivers skipped
			var cp := "res://enemies/parts/%s_chunk_%d.png" % [e.type, i]
			if ResourceLoader.exists(cp):
				var ct: Texture2D = load(cp)
				if ct.get_width() >= 20:
					list.append(ct)
		if list.is_empty():
			var tex: Texture2D = EnemyRig._m(String(e.type) + "_body") if EnemyRig.is_machine(String(e.type)) else EnemyRig._t(String(e.type) + "_body")   # a family creature whose chunk row is not painted yet: six cuts of its body picture
			var ts := tex.get_size()
			for gy in 3:
				for gx in 2:
					var at := AtlasTexture.new()
					at.atlas = tex
					at.region = Rect2(ts.x * gx * 0.5, ts.y * gy / 3.0, ts.x * 0.5, ts.y / 3.0)
					list.append(at)
		_shard_atlas[e.type] = list
	var bug_px: float = float(def.size) * 1.35
	var tilt: float = float(e.get("tilt_s", 0.0))
	var pieces: Array = _shard_atlas[e.type]
	for i in pieces.size():
		if Perf.lite() and i % 2 == 1:
			continue   # battery saver: half the shards
		var at: Texture2D = pieces[i]
		var off: Vector2
		var sz: Vector2
		if at is AtlasTexture:
			# a cut of the body: starts where it sat on the whole bug
			var s: float = bug_px / 220.0 * ((0.68 if e.get("mini", false) else 0.9) if _is_boss(e) else 1.0)   # a boss is drawn smaller than its table size (see _draw_enemy)
			off = (Vector2(at.region.position.x + at.region.size.x * 0.5, at.region.position.y + at.region.size.y * 0.5) - at.atlas.get_size() * 0.5) * s
			sz = at.region.size * s
		else:
			# a painted chunk: about a third of the bug tall, thrown from a spot on the body
			off = Vector2.from_angle(TAU * i / pieces.size() + rng.randf() * 0.6) * bug_px * 0.25
			sz = at.get_size() * (bug_px * 0.42 / maxf(at.get_height(), 1.0))
		var dir := off.normalized() if off.length() > 0.1 else Vector2.from_angle(rng.randf() * TAU)
		_shards.append({"at": at, "sz": sz, "pos": e.pos + off.rotated(tilt), "vel": dir.rotated(tilt) * rng.randf_range(90.0, 200.0) + Vector2(0, -60.0) + e.vel * 0.3,
			"rot": tilt + rng.randf_range(-0.6, 0.6), "spin": rng.randf_range(-7.0, 7.0), "life": SHARD_LIFE})

func _update_shards(delta: float) -> void:
	var live: Array = []
	for sh in _shards:
		sh.life -= delta
		if sh.life <= 0.0:
			continue
		sh.vel.y += 480.0 * delta
		sh.vel.x *= pow(0.985, delta * 60.0)   # (per second, as at 60 fps)
		sh.pos += sh.vel * delta
		sh.rot += sh.spin * delta
		live.append(sh)
	_shards = live

func _draw_shards() -> void:
	for sh in _shards:
		var at: Texture2D = sh.at
		var a: float = clampf(float(sh.life) / SHARD_LIFE * 1.6, 0.0, 1.0)
		var sz: Vector2 = sh.sz
		draw_set_transform(sh.pos, sh.rot, Vector2.ONE)
		draw_texture_rect(at, Rect2(-sz * 0.5, sz), false, Color(1, 1, 1, a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# LUNA'S HIT PICTURES for the hero's element (fx/shots/<element>_<piece>.png via Shots.tex): the
# name to give _fx_add, or "" while that piece is not painted (the old spark then).
var _shot_fx_miss := {}
func _shot_fx(piece: String) -> String:
	var key := _shot_key + "_" + piece
	if _fx_tex.has(key):
		return key
	if _shot_fx_miss.has(key):
		return ""
	var t2 := Shots.tex(_shot_key, piece)
	if t2 == null:
		_shot_fx_miss[key] = true
		return ""
	_fx_tex[key] = t2
	return key

# n loose bits (snowflake, chip, sparkle, puff) thrown out from a hit
func _shot_bits(pos: Vector2, n: int, speed: float) -> void:
	for i in n:
		var nm := _shot_fx("bit_%d" % rng.randi_range(0, 3))
		if nm == "" or Perf.lite():
			return
		var a := rng.randf() * TAU
		_fx_add(nm, pos, rng.randf_range(9.0, 15.0), rng.randf_range(0.35, 0.6), a, 1.0, Color(1, 1, 1, 0.9))
		fxs[-1]["vel"] = Vector2(cos(a), sin(a)) * speed * rng.randf_range(0.5, 1.0)
		fxs[-1]["spin"] = rng.randf_range(-5.0, 5.0)

# ICE FIELD (the cannon's Lv.30 milestone): a patch where a boulder burst; bugs on it are slowed
func _update_patches(delta: float) -> void:
	if _ice_patches.is_empty():
		return
	var keep: Array = []
	for p in _ice_patches:
		p.t = float(p.t) - delta
		if float(p.t) <= 0.0:
			continue
		keep.append(p)
		for e in enemies:
			if p.get("burn", false):   # Lava pool: it burns in place of slowing (a boss burns a fifth as fast)
				if e.type != "spore" and Vector2(e.pos).distance_to(p.pos) < float(p.r) + float(e.r) * 0.5:
					_ignite(e, 0.6, (0.008 if _is_boss(e) else 0.04) * float(e.hp_max))
				continue
			if not _is_boss(e) and Vector2(e.pos).distance_to(p.pos) < float(p.r) + float(e.r) * 0.5:
				e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.3)
				e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
	_ice_patches = keep

# LAVA POOLS (the fire cannon s Lv.30 chip): Luna s pool of molten rock (0.83 of her picture), on the normal
# layer UNDER the bugs, its glow breathing; the code disc in _draw_patches stays the fallback
func _draw_lava_pools() -> void:
	if not _p2.has("lava_pool"):
		return
	for p in _ice_patches:
		if not p.get("burn", false):
			continue
		var k := clampf(float(p.t) / 0.6, 0.0, 1.0) * clampf((float(p.max) - float(p.t)) / 0.25, 0.0, 1.0)
		var lw: float = float(p.r) * 2.0 / 0.83
		var hot: float = 1.0 + 0.12 * sin(time_alive * 5.0 + float(p.pos.x))
		draw_set_transform(Vector2(p.pos), float(p.pos.x) * 0.37, Vector2.ONE)
		draw_texture_rect(_p2["lava_pool"], Rect2(-lw * 0.5, -lw * 0.5, lw, lw), false, Color(hot, hot, hot, 0.92 * k))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_patches() -> void:
	var col: Color = Shots.colours(_shot_key)[1]
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for p in _ice_patches:
		var k := clampf(float(p.t) / 0.6, 0.0, 1.0) * clampf((float(p.max) - float(p.t)) / 0.25, 0.0, 1.0)
		if p.get("burn", false) and _p2.has("lava_pool"):   # a Lava pool is lava (Luna, pack 2): drawn under the bugs by _draw_lava_pools
			continue
		if _bolt_set != "frost" and not p.get("burn", false) and _p2.has("field"):   # the other heroes slow fields: her white rings (0.88 of the picture) in his colour, two layers turning against each other
			var fw: float = float(p.r) * 2.0 / 0.88
			for j in 2:
				_fx.draw_set_transform(Vector2(p.pos), time_alive * (0.25 if j == 0 else -0.4), Vector2.ONE * (1.0 if j == 0 else 0.72))
				_fx.draw_texture_rect(_p2["field"], Rect2(-fw * 0.5, -fw * 0.5, fw, fw), false, Color(col.lerp(Color.WHITE, 0.15), (0.5 if j == 0 else 0.3) * k))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		if _p1.has("ice_patch") and not p.get("burn", false) and _bolt_set == "frost":   # Luna s sheet of cracked ice (the sheet is 0.8 of her picture)
			var pw: float = float(p.r) * 2.5
			_fx.draw_texture_rect(_p1["ice_patch"], Rect2(Vector2(p.pos) - Vector2(pw, pw) * 0.5, Vector2(pw, pw)), false, Color(1, 1, 1, 0.6 * k))
			continue
		Backdrop.dot(_fx, p.pos, float(p.r), Color(col, 0.13 * k))
		Backdrop.dot(_fx, p.pos, float(p.r) * 0.66, Color(col, 0.1 * k))
		_fx.draw_arc(p.pos, float(p.r), 0.0, TAU, 40, Color(col.lerp(Color.WHITE, 0.5), 0.5 * k), 1.5, true)
		var bit := _shot_fx("bit_0")
		if bit != "":
			for i in 5:
				var a := i * 1.2566 + time_alive * 0.5
				var bp: Vector2 = Vector2(p.pos) + Vector2(cos(a), sin(a)) * float(p.r) * 0.55
				_fx.draw_texture_rect(_fx_tex[bit], Rect2(bp - Vector2(7, 7), Vector2(14, 14)), false, Color(1, 1, 1, 0.8 * k))

func _fx_add(name: String, pos: Vector2, size: float, life: float, rot: float = 0.0, grow: float = 1.5, col: Color = Color.WHITE) -> void:
	# a ceiling on live effects (efficiency pass, 27): the oldest goes first on a crowded screen,
	# and battery saver keeps half as many
	var cap: int = 90 if Perf.lite() else 180
	if fxs.size() >= cap:
		fxs.pop_front()
	fxs.append({"tex": name, "pos": pos, "size": size, "rot": rot, "life": life, "max": life, "grow": grow, "col": col})

# The additive light layer: Luna's shot and hit sprites (painted on black, so they
# only add light), turret charge glows and beams.
func _draw_fx() -> void:
	_draw_zaps()
	_draw_ways()   # FAMILY WAYS: weld lines, wards, the line a strike will take
	_draw_drone_light()
	_draw_guard_light()
	_draw_patches()
	_draw_special()
	_draw_bossfx()   # Luna s boss shots: noted by the fight s drawing, drawn here as light
	_hk_draw()   # the second six: cones, ability effects
	_mx.draw_light(_fx, soldier_pos, Backdrop.core_eye(FIELD_W, BASE_Y))   # Luna s motion extras (motion_fx.gd)
	_draw_death_pops()   # Luna s death pop and its sparks (light, like fx/impact.png), when painted
	_draw_boss_fx()   # Luna s boss blast, shock and debris (job 6), when painted
	_draw_fx7()   # Luna s job 7: the Core Pulse wave, theme powers, the hero s cast (when painted)
	for f in _fxs_by_picture():
		var k: float = 1.0 - f.life / f.max
		var tex: Texture2D = _fx_tex[f.tex]
		var w: float = float(f.size) * lerpf(1.0, float(f.grow), 1.0 - (1.0 - k) * (1.0 - k))
		if String(f.tex) == "nova":
			w *= _nova_k
		var h: float = w * tex.get_height() / tex.get_width()
		var col: Color = f.col
		_fx.draw_set_transform(f.pos, f.rot, Vector2.ONE)
		_fx.draw_texture_rect(tex, Rect2(-w * 0.5, -h * 0.5, w, h), false, Color(col.r, col.g, col.b, pow(1.0 - k, 1.2)))
	# Sentry tracers: the bright head sits on the bullet, the tail trails behind; a flak shell
	# is the same tracer, short and orange (dev196)
	var tr: Texture2D = _fx_tex["sentry_tracer"]
	for bl in bullets:
		if bl.col != "tracer" and bl.col != "shell":
			continue
		var L: float = 30.0 if bl.col == "tracer" else 20.0
		var th: float = L * tr.get_height() / tr.get_width()
		_fx.draw_set_transform(bl.pos, bl.vel.angle(), Vector2.ONE)
		_fx.draw_texture_rect(tr, Rect2(-L * 0.9, -th * 0.5, L, th), false, Color.WHITE if bl.col == "tracer" else Color(1.0, 0.7, 0.35))
	# THE RIFLE'S STREAM (Shots.draw_stream): one ribbon from the muzzle through every stream bolt
	# in the air, newest first, per lane (extra bolts from cards run as their own streams). Each bolt
	# keeps the line it was fired on, so the ribbon bends when he moves, like a water gun.
	if _shot_shape == "stream":
		var lanes := {}
		for bl in bullets:
			if String(bl.get("shape", "")) == "stream":
				var ln := int(bl.get("lane", 0))
				if not lanes.has(ln):
					lanes[ln] = []
				lanes[ln].append(bl)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var reach := float(_weapon().get("range", 340.0))
		for ln in lanes:
			var arr: Array = lanes[ln]
			arr.sort_custom(func(a, b): return int(a.sn) > int(b.sn))
			var run := PackedVector2Array()
			if time_alive - float(arr[0].get("born", 0.0)) < 0.3 and not picking:
				run.append(_muzzle_world())
			for bl in arr:
				if run.size() > 0 and run[run.size() - 1].distance_to(bl.pos) > Shots.STREAM_GAP:
					Shots.draw_stream(_fx, run, _shot_key, time_alive, reach)
					run = PackedVector2Array()
				run.append(bl.pos)
			Shots.draw_stream(_fx, run, _shot_key, time_alive, reach)
	# the pilot's bolts: Luna's energy bolt, its bright head on the bullet (Heavy Bolts:
	# bigger and brighter)
	var bt0: Texture2D = _fx_tex["bolt"]
	var bw: float = minf(1.0 + (damage_mult - 1.0) * 1.6, 2.0)   # capped (it had no limit: at a high hero level the drone s bolt was a smear across the screen)
	for bl in bullets:
		if bl.col == "tracer" or bl.col == "purple" or bl.col == "shell":
			continue
		if bl.col == "missile":
			_fx.draw_set_transform(bl.pos, bl.vel.angle(), Vector2.ONE)
			_fx.draw_texture_rect(bt0, Rect2(-20, -5, 24, 10), false, Color(0.85, 0.5, 1.0))
			continue
		var big: float = 1.6 if bl.get("big", false) else (1.25 if bl.get("pierce", false) else 1.0)
		# WHAT THE WEAPON FIRES (Shots): pellets, balls, a stream or one big shot, in the hero's element
		if bl.has("shape"):
			_fx.draw_set_transform(bl.pos, bl.vel.angle(), Vector2.ONE)
			if Shots.draw(_fx, String(bl.shape), _shot_key, (1.0 + (big - 1.0) * 0.7) * (0.9 + 0.1 * minf(bw, 2.0)) * float(bl.get("sz", 1.0)), int(bl.get("sn", 0)), time_alive, time_alive - float(bl.get("born", time_alive))):
				continue
		# the cards change how a bolt LOOKS (Luna's bolt designs): a needle with a ring for
		# rail / piercing shots, a crackling bolt for Chain Spark, a fat slug for Heavy Bolts,
		# twin strands for Burst Fire; Frost Rounds tint them icy
		var look := ""
		if bl.get("rail", false) or pierce_level > 0:
			look = "bolt_rail"
		elif int(bl.get("spark", 0)) > 0:
			look = "bolt_spark"
		# (Rudy, dev209: the twisted "DNA" twin and the pill-shaped heavy looked wrong: Heavy Bolts
		# and Burst Fire now draw Luna's own bolt, bigger and hotter, or as two thin parallel bolts)
		var tint := Color(0.78, 0.95, 1.0) if bl.get("frost", false) else Color.WHITE
		_fx.draw_set_transform(bl.pos, bl.vel.angle(), Vector2.ONE)
		if look != "":
			var lt: Texture2D = PilotRig.tinted(_fx_tex[look], _bolt_set)
			var LL: float = {"bolt_rail": 38.0, "bolt_spark": 32.0, "bolt_heavy": 24.0 + 6.0 * bw, "bolt_twin": 28.0}[look] * big
			var lh: float = LL * lt.get_height() / lt.get_width()
			_fx.draw_texture_rect(lt, Rect2(-LL * 0.8, -lh * 0.5, LL, lh), false, tint)
			continue
		if bl.get("drone", false):   # the drone s own bolt: a plain bolt in the DRONE s element colour, never fattened by the hero s damage or his cards
			var dL: float = 24.0 * big
			var dh: float = dL * bt0.get_height() / bt0.get_width()
			_fx.draw_texture_rect(PilotRig.tinted(bt0, _drone_el if _drone_el != "" else _bolt_set), Rect2(-dL * 0.85, -dh * 0.5, dL, dh), false, Color.WHITE)
			continue
		var BL := 26.0 * (0.85 + 0.15 * bw) * big
		var bth: float = BL * bt0.get_height() / bt0.get_width() * bw * (1.2 if big > 1.3 else 1.0)
		var btx: Texture2D = PilotRig.tinted(bt0, _bolt_set)
		var heavy: bool = int(card_levels.get("heavy_bolts", 0)) > 0
		if heavy:
			# Heavy Bolts: the same bolt, longer and fatter, with a hot white core on top
			BL *= 1.25
			bth *= 1.35
		if burst_count > 1 and not heavy:
			# Burst Fire: two thin bolts side by side
			for sgn in [-1.0, 1.0]:
				_fx.draw_texture_rect(btx, Rect2(-BL * 0.85, -bth * 0.32 + sgn * bth * 0.3, BL * 0.9, bth * 0.64), false, tint)
			continue
		_fx.draw_texture_rect(btx, Rect2(-BL * 0.85, -bth * 0.5, BL, bth), false, tint)
		if heavy:
			_fx.draw_texture_rect(btx, Rect2(-BL * 0.6, -bth * 0.22, BL * 0.6, bth * 0.44), false, Color(1, 1, 1, 0.8))
	# a boss still arriving is untouchable (_can_hurt): a pulsing veil of light says so (dev164)
	for e in enemies:
		if _is_boss(e) and not e.get("arrived", false):
			var pulse := 0.5 + 0.5 * sin(time_alive * 6.0)
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			Backdrop.soft_glow(_fx, e.pos, float(e.r) * 1.7, Color(0.8, 0.55, 1.0, 0.2 + 0.12 * pulse))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# The effects in the order they are drawn: those that share a picture one after another, so the phone
# draws each picture's lot in one go, not one draw call per effect (performance pass 2026-11-30). This is
# the layer of light: light adds up to the same picture in any order.
var _fx_lots := {}

func _fxs_by_picture() -> Array:
	if fxs.size() < 3:
		return fxs
	for k in _fx_lots:
		(_fx_lots[k] as Array).clear()
	for f in fxs:
		if not _fx_lots.has(f.tex):
			_fx_lots[f.tex] = []
		(_fx_lots[f.tex] as Array).append(f)
	var out: Array = []
	for k in _fx_lots:
		out.append_array(_fx_lots[k])
	return out

func _fx_sprite(name: String, pos: Vector2, size: float, alpha: float) -> void:
	var tex: Texture2D = _fx_tex[name]
	var h: float = size * tex.get_height() / tex.get_width()
	_fx.draw_set_transform(pos, 0.0, Vector2.ONE)
	_fx.draw_texture_rect(tex, Rect2(-size * 0.5, -h * 0.5, size, h), false, Color(1, 1, 1, alpha))

# Top bar layout (drawn by _draw_hud on the _hc layer)
const HUD_H := 70.0                  # bar height (the XP bar runs along its bottom)
const PAUSE_RECT := Rect2(FIELD_W - 52, 10, 38, 36)
const SPEED_RECT := Rect2(FIELD_W - 98, 10, 38, 36)
const CARDS_RECT := Rect2(FIELD_W - 144, 10, 38, 36)

var _intro_y := HUD_H + 34.0     # where the NEW ENEMY card sits this frame (set in _draw_hud)
var _hud_score_n := -1
var _hud_score := "0"
# a whole number grouped in threes for the HUD and the end screens: 1234567 -> "1,234,567"
static func _grp(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out

# a big number said short: 2,937,400 -> "2.9M", 334,567 -> "335k", small ones whole
static func _short(n: int) -> String:
	if n >= 999500:   # (999,500+ rounded to "1000k", night round 4)
		return "%.1fM" % (n / 1000000.0)
	if n >= 10000:
		return "%dk" % roundi(n / 1000.0)
	return _grp(n)

# A small glass button on the top bar (lit cyan while its panel is open / active).
func _hud_frame(p: Rect2, active: bool) -> void:
	var sb := UIKit.pill(Color(0.07, 0.2, 0.3, 0.92) if active else Color(0.055, 0.09, 0.157, 0.86), 12, Vector2.ZERO)
	if active:
		sb.border_color = Color(0.31, 0.88, 1.0, 0.9)
		sb.set_border_width_all(1)
	_hc.draw_style_box(sb, p)

# Luna's heart; a lost heart shows as a dark, see-through shape.
func _draw_heart(c: Vector2, s: float, on: bool) -> void:
	var ht: Texture2D = _tex["ui_heart"]
	var hw := s * 2.3
	var hh: float = hw * ht.get_height() / ht.get_width()
	_hc.draw_texture_rect(ht, Rect2(c.x - hw * 0.5, c.y - hh * 0.5, hw, hh), false, Color(1, 1, 1) if on else Color(0.25, 0.28, 0.4, 0.45))

# The battle's top bar in the Home Glass look (Rudy, dev111): a dark shade behind the
# notch, a floating glass capsule with the stage, timer and glass buttons on row 1, score,
# wave pips and hearts on row 2, then the run XP as a cyan-to-purple bar under it with
# the run level on a glass chip.
func _draw_hud() -> void:
	if _preview:
		return
	var cyan := Color(0.18, 0.9, 1.0)
	var muted := Color(0.62, 0.70, 0.84)
	_draw_hurt_edge()
	if _safe_top > 0.0:
		_hc.draw_rect(Rect2(0, -_safe_top - 2.0, FIELD_W, _safe_top + 6.0), Color(0.02, 0.03, 0.08, 0.85))
	# the clean top bar (2026-11-10, the battle's style pass): no frame, a soft shade that fades into
	# the sky, the stage big on the left, three roomy buttons on the right, then one quiet row: wave
	# pips, the score, the HP bar. Nothing touches the screen edge (Rudy, dev209).
	var navy := Color(0.027, 0.047, 0.094)
	_hc.draw_primitive(PackedVector2Array([Vector2(0, 0), Vector2(FIELD_W, 0), Vector2(FIELD_W, HUD_H + 16.0), Vector2(0, HUD_H + 16.0)]),   # (a four-corner shade: a primitive batches, a polygon does not)
		PackedColorArray([Color(navy, 0.9), Color(navy, 0.9), Color(navy, 0.0), Color(navy, 0.0)]), PackedVector2Array())
	# row 1: stage number (white) and name (cyan), then the run time
	# the stage title and the clock are built once per change, not per frame (efficiency pass, 27)
	var hud_key: int = (wave_index if horde or boss_rush else 0) * 1000 + stage   # rebuilt on a new stage too (Next stage keeps the scene)
	if _hud_title == "" or _hud_title_key != hud_key:
		_hud_title_key = hud_key
		_hud_num = "" if run_mode else "%d " % stage
		_hud_nx = 16.0 + title_font.get_string_size(_hud_num, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		_hud_title = (("TRIAL · " + String(Promotion.RANKS[promo].name)) if promo >= 0 else (("%s TRIAL %d" % [Heroes.element_name(String(etrial.el)), int(etrial.step) + 1]) if not etrial.is_empty() else (("HORDE · WAVE %d" % (wave_index + 1)) if horde else ("TODAY'S MISSION" if daily else (("BOUNTY · " + Bounties.name_of(stage)) if bounty != "" else (String(Events.theme().name) if event_run else (("EXPEDITION · " + String(Runs.KINDS[_run_kind()].name)) if run_mode else StageData.stage_name(stage)))))))).to_upper()
		if boss_rush:
			_hud_title = "BOSS RUSH · %d" % (wave_index + 1)
	_hc.draw_string(title_font, Vector2(16, 34), _hud_num, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
	_hc.draw_string(title_font, Vector2(_hud_nx, 33), _hud_title, HORIZONTAL_ALIGNMENT_LEFT, CARDS_RECT.position.x - 64.0 - _hud_nx, 13, UIKit.GOLD if _is_trial() else (Color(1.0, 0.6, 0.3) if horde else cyan))
	var whole_s := int(time_alive)
	if whole_s != _hud_clock_s:
		_hud_clock_s = whole_s
		_hud_clock = "%02d:%02d" % [whole_s / 60, whole_s % 60]
	_hc.draw_string(hud_font, Vector2(CARDS_RECT.position.x - 90, 33), _hud_clock, HORIZONTAL_ALIGNMENT_RIGHT, 80, 13, muted)
	if Perf.show_fps:   # Settings > frame counter
		_hc.draw_string(hud_font, Vector2(18, HUD_H + 34), "%d fps" % Engine.get_frames_per_second(), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(muted, 0.8))
	# cards button: three small fanned cards
	_hud_frame(CARDS_RECT, _cards_open)
	var cc := CARDS_RECT.get_center()
	for k in 3:
		_hc.draw_set_transform(cc + Vector2((k - 1) * 4.0, 2.0), (k - 1) * 0.28, Vector2.ONE)
		_hc.draw_rect(Rect2(-5, -8, 10, 14), Color(0.05, 0.08, 0.16))
		_hc.draw_rect(Rect2(-5, -8, 10, 14), Color(0.85, 0.75, 1.0) if k == 1 else Color(cyan, 0.9), false, 1.2)
	_hc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# game speed
	var sp_open := _speeds().size() > 1   # only once a second speed is open (stage 10, or the speed pack): nothing locked on show
	if _speed_btn:
		_speed_btn.visible = sp_open
	if sp_open:
		_hud_frame(SPEED_RECT, game_speed > 1.0)
		_hc.draw_string(title_font, SPEED_RECT.position + Vector2(0, 23), "x%s" % (str(game_speed) if game_speed != 1.0 else "1"), HORIZONTAL_ALIGNMENT_CENTER, SPEED_RECT.size.x, 13, Color.WHITE)
	# pause button: two bars (a play arrow while paused)
	var p := PAUSE_RECT
	_hud_frame(p, paused)
	var pc := p.get_center()
	if paused:
		_hc.draw_colored_polygon(PackedVector2Array([pc + Vector2(-5, -8), pc + Vector2(8, 0), pc + Vector2(-5, 8)]), Color.WHITE)
	else:
		_hc.draw_style_box(UIKit.pill(Color.WHITE, 2, Vector2.ZERO), Rect2(pc + Vector2(-6.5, -8), Vector2(4, 16)))
		_hc.draw_style_box(UIKit.pill(Color.WHITE, 2, Vector2.ZERO), Rect2(pc + Vector2(2.5, -8), Vector2(4, 16)))
	# row 2: waves as pips (a count when there are many), the score, the HP bar
	var y2 := 60.0
	var wave_now := mini(wave_index + 1, waves.size())
	var wx := 17.0
	if waves.size() <= 10:
		for i in waves.size():
			var pr := Rect2(wx + i * 13.0, y2 - 8.0, 9.0, 5.0)
			_hc.draw_style_box(UIKit.pill(Color.WHITE if i == wave_now - 1 else (Color(cyan, 0.85) if i < wave_now - 1 else Color(1, 1, 1, 0.16)), 2, Vector2.ZERO), pr)
		wx += waves.size() * 13.0 + 10.0
	else:
		_hc.draw_string(hud_font, Vector2(wx, y2), "WAVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, muted)
		_hc.draw_string(title_font, Vector2(wx + 38.0, y2), "%d/%d" % [wave_now, waves.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
		wx += 96.0
	# the wave timer: a thin bar under the wave counter that empties (cyan, then amber, then red), no words
	if _wave_t > 0.0 and _wave_t_max > 0.0 and not picking:
		var tbw: float = maxf(wx - 27.0, 40.0)
		var tf: float = clampf(_wave_t / _wave_t_max, 0.0, 1.0)
		var tcol: Color = cyan if tf > 0.5 else (Color(1.0, 0.75, 0.3) if tf > 0.25 else Color(1.0, 0.4, 0.35))
		_hc.draw_rect(Rect2(17.0, y2 + 5.0, tbw, 2.0), Color(1, 1, 1, 0.12))
		_hc.draw_rect(Rect2(17.0, y2 + 5.0, tbw * tf, 2.0), tcol)
	# how many bugs this wave still holds (waiting to arrive + on the field): the player sees its end coming
	var left_n: int = wave_queue.size() + enemies.size()
	if left_n != _hud_left_n:
		_hud_left_n = left_n
		_hud_left = "%d left" % left_n
	if left_n > 0 and not picking:
		_hc.draw_string(title_font, Vector2(wx + 6.0, y2), _hud_left, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.85))
		wx += 14.0 + 7.0 * _hud_left.length()
	if score != _hud_score_n:   # grouped in threes, rebuilt only when it changes
		_hud_score_n = score
		_hud_score = _grp(score)
	_hc.draw_string(title_font, Vector2(wx + 6.0, y2), _hud_score, HORIZONTAL_ALIGNMENT_LEFT, FIELD_W - 200.0 - wx, 12, muted)
	# the pilot's HP bar (dev172: HP instead of hearts): a red pill with the number in it, at the right
	var bar := Rect2(FIELD_W - 174.0, y2 - 11.0, 160.0, 12.0)
	var heart: Texture2D = _tex["ui_heart"]
	_hc.draw_texture_rect(heart, Rect2(bar.position.x - 20.0, y2 - 13.0, 15.0, 15.0 * heart.get_height() / heart.get_width()), false)
	_hc.draw_style_box(UIKit.pill(Color(0.16, 0.05, 0.08, 0.9), 6, Vector2.ZERO), bar)
	var hk := clampf(pilot_hp / maxf(pilot_hp_max, 1.0), 0.0, 1.0)
	if _hp_lag > hk + 0.003:   # what the last hit took: a pale chunk that holds, then shrinks (_hud_bars_step)
		_hc.draw_style_box(UIKit.pill(Color(1.0, 0.86, 0.86, 0.6), 6, Vector2.ZERO), Rect2(bar.position, Vector2(maxf(bar.size.x * _hp_lag, 12.0), bar.size.y)))
	if hk > 0.0:
		var hcol: Color = Color(1.0, 0.35, 0.42) if hk > 0.3 else Color(1.0, 0.2, 0.25)
		_hc.draw_style_box(UIKit.pill(hcol.lerp(Color.WHITE, 0.7 * _hp_flash), 6, Vector2.ZERO), Rect2(bar.position, Vector2(maxf(bar.size.x * hk, 12.0), bar.size.y)))
	_hc.draw_string(title_font, Vector2(bar.position.x, y2 - 1.0), "%d / %d" % [ceili(pilot_hp), roundi(pilot_hp_max)], HORIZONTAL_ALIGNMENT_CENTER, int(bar.size.x), 10, Color.WHITE)
	# a trial's advantages and disadvantages, announced under the bar for the first seconds
	if not _mods.is_empty() and _ann_now == "twists" and _ann_hold > 0.0 and not picking:   # its turn among the announcements (_announce: after the star box, never under a NEW ENEMY card)
		var ma: float = clampf(_ann_hold, 0.0, 1.0) * clampf((TWIST_LIFE - _ann_hold) * 2.0, 0.0, 1.0)
		var my := HUD_H + 64.0
		for e in enemies:   # a boss on the field at the start (Boss Rush): the lines go under her bar
			if _is_boss(e):
				my += 34.0
		for m in _mods:   # Luna's twist icon beside each line; green good, red bad (dev189)
			if not Promotion.MODS.has(m):
				continue
			var txt := "%s: %s" % [String(Promotion.MODS[m].name).to_upper(), Promotion.MODS[m].text]
			var ico: Texture2D = _tex.get("tw_" + String(m))
			var tw: float = hud_font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			var x0: float = FIELD_W * 0.5 - (tw + (22.0 if ico else 0.0)) * 0.5
			if ico:
				_hc.draw_texture_rect(ico, Rect2(x0, my - 14.0, 18.0, 18.0), false, Color(1, 1, 1, ma))
				x0 += 22.0
			_hc.draw_string(hud_font, Vector2(x0, my), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(Promotion.GOOD_COL if Promotion.MODS[m].good else Promotion.BAD_COL, ma))
			my += 18.0
	# run XP: a thin pill under the bar, filled cyan to purple, the run level on a chip
	var need := _xp_need()
	var xp := clampf(run_xp / need, 0.0, 1.0)
	if _xp_shown >= 0.0 and not Perf.lite():   # the shown fill chases the real one and wraps through the end (_hud_bars_step)
		xp = clampf(_xp_shown - floorf(_xp_shown), 0.0, 1.0)
	var track := Rect2(70, HUD_H + 7, FIELD_W - 84, 5)
	if not _rc_on: _hc.draw_style_box(UIKit.pill(Color(0.1, 0.153, 0.25, 0.9), 3, Vector2.ZERO), track)
	if xp > 0.02 and not _rc_on:   # (an Expedition has no XP bar: nothing levels in its fights)
		var fr := Rect2(track.position, Vector2(track.size.x * xp, track.size.y))
		var pts := Glass.box(fr, 2.5).slice(0, -1)
		var cols := PackedColorArray()
		for q in pts:
			cols.append(Glass.CYAN.lerp(Glass.PURPLE, clampf((q.x - track.position.x) / track.size.x, 0.0, 1.0)))
		_hc.draw_polygon(pts, cols)
	if _xp_flash > 0.0 and not _rc_on:   # a level came: the track blinks as the fill wraps round
		_hc.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.55 * _xp_flash), 3, Vector2.ZERO), track)
	var chip := Rect2(14, HUD_H, 48, 19)
	if not _rc_on: _hc.draw_style_box(UIKit.pill(Color(0.094, 0.145, 0.239, 0.95), 9, Vector2.ZERO), chip)
	if not _rc_on: _hc.draw_string(title_font, Vector2(chip.position.x, chip.position.y + 14), "LV %d" % run_level, HORIZONTAL_ALIGNMENT_CENTER, chip.size.x, 11, Color(0.9, 0.84, 1.0))
	_draw_card_row(Vector2(14.0, HUD_H + 26.0))   # its own row under the XP bar
	_draw_auto_btn()
	if _lesson == 3 and _outro_t < 0.0:
		_draw_lesson()   # the ability lesson: rings and the hand at the core while the world waits (CORE TAP)
	_draw_wing_chip()
	_draw_overdrive()
	if picking:   # a pick is open over the fight: the passing items (streak, boss bar, NEW ENEMY card) stay out of its way
		return
	_draw_streak()
	_draw_move_tip()
	var bar_n := 0
	for e in enemies:
		if _is_boss(e):
			e["bar_slot"] = bar_n   # two bosses (a Boss Rush pair): the second bar sits under the first
			bar_n += 1
			_draw_boss_bar(e)
	# the NEW ENEMY card sits under whatever is above it: the card row, then the boss bar(s)
	_intro_y = HUD_H + (34.0 if card_levels.is_empty() else 54.0)
	if bar_n > 0:
		_intro_y = HUD_H + (64.0 if card_levels.is_empty() else 82.0) + 26.0 * bar_n
	_draw_objectives_banner()
	_draw_intro()

# A boss's health in stacked layers (8 for a boss, 5 for a mini-boss): the bar empties
# one colour at a time, the next colour shows underneath, "x3" counts what is left,
# a white chunk trails each hit and the bar flashes when a layer breaks.
const BOSS_LAYER_COLS := [Color(0.95, 0.30, 0.40), Color(1.0, 0.55, 0.25), Color(1.0, 0.85, 0.3), Color(0.45, 0.9, 0.5),
	Color(0.3, 0.85, 1.0), Color(0.35, 0.5, 1.0), Color(0.80, 0.40, 1.0), Color(1.0, 0.45, 0.75)]

func _boss_layers(e: Dictionary) -> int:
	return 5 if e.get("mini", false) else 8   # was 3 / 5 (dev209: bosses last longer)

func _draw_boss_bar(e: Dictionary) -> void:
	_boss_scene_hud(e)   # BOSS ENTRANCE AND DEFEAT: the warning stripes, her name, the white flash
	var a: float = smoothstep(0.0, 1.0, _boss_bar_in)
	if a <= 0.0:
		return
	var layers := _boss_layers(e)
	var f := clampf(e.hp / e.hp_max, 0.0, 1.0) * float(e.get("bar_fill", 1.0))   # the bar fills as she comes in
	var lag := clampf(_boss_bar_hp / e.hp_max, 0.0, 1.0) * float(e.get("bar_fill", 1.0))
	var cur := maxi(ceili(f * layers - 0.0001), 1)        # layers left, counting the one in use
	var fill := clampf(f * layers - (cur - 1), 0.0, 1.0)
	var lag_fill := clampf(lag * layers - (cur - 1), 0.0, 1.0)
	var bw := 260.0
	var by := HUD_H + (56.0 if card_levels.is_empty() else 74.0) - 8.0 * (1.0 - a) + 26.0 * float(e.get("bar_slot", 0))   # under the card row when there is one
	var r := Rect2(FIELD_W * 0.5 - bw * 0.5, by, bw, 8)
	var cut := 5.0
	var frame := PackedVector2Array([r.position + Vector2(-cut - 3, 4), r.position + Vector2(-3, -3), Vector2(r.end.x + 3, r.position.y - 3),
		Vector2(r.end.x + cut + 3, r.position.y + 4), Vector2(r.end.x + 3, r.end.y + 3), Vector2(r.position.x - 3, r.end.y + 3), r.position + Vector2(-cut - 3, 4)])
	_hc.draw_colored_polygon(frame, Color(0.03, 0.045, 0.10, 0.85 * a))
	var col: Color = BOSS_LAYER_COLS[(cur - 1) % BOSS_LAYER_COLS.size()]
	# the next layer down shows under the current one
	if cur > 1:
		_hc.draw_rect(r, Color(BOSS_LAYER_COLS[(cur - 2) % BOSS_LAYER_COLS.size()], 0.55 * a))
	_hc.draw_rect(Rect2(r.position, Vector2(bw * lag_fill, r.size.y)), Color(1, 1, 1, 0.75 * a))
	_hc.draw_rect(Rect2(r.position, Vector2(bw * fill, r.size.y)), Color(col, a))
	_hc.draw_line(r.position + Vector2(0, 1), Vector2(r.position.x + bw * fill, r.position.y + 1), Color(1, 1, 1, 0.35 * a), 1.0)   # top sheen
	# quarter ticks
	for k in range(1, 4):
		var tx := r.position.x + bw * k * 0.25
		_hc.draw_line(Vector2(tx, r.position.y), Vector2(tx, r.end.y), Color(0.03, 0.045, 0.10, 0.6 * a), 1.0)
	var edge := Color(1, 1, 1, a).lerp(Color(col, a), 1.0 - _boss_flash)
	_hc.draw_polyline(frame, Color(edge, (0.6 + 0.4 * _boss_flash) * a), 1.0 + _boss_flash, true)
	var bname: String = String(StageData.ENEMIES[e.type].get("name", String(e.type).replace("_", " "))).to_upper()
	if e.get("mini", false) and e.type != "wrecker" and e.type != "smelter" and e.type != "refractor" and e.type != "tempest" and e.type != "overseer" and e.type != "thornwing":
		bname = "YOUNG " + bname   # a mid-stage or zone-A young boss (the Wrecker is its own thing)
	_hc.draw_string(title_font, Vector2(r.position.x, by - 7), bname, HORIZONTAL_ALIGNMENT_LEFT, bw - 40, 11, Color(1, 0.85, 0.9, a))
	_hc.draw_string(title_font, Vector2(r.end.x - 40, by - 7), "x%d" % cur, HORIZONTAL_ALIGNMENT_RIGHT, 40, 12 + int(4.0 * _boss_flash), Color(col.lightened(0.3), a))

# "NEW ENEMY" card under the top bar, the first time a player meets a bug type. It
# slides in, stays a few seconds and fades; the game keeps running behind it.
func _draw_intro() -> void:
	if _intro.is_empty():
		return
	var t: float = _intro.t
	var a: float = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(3.5, 4.0, t))
	var id: String = _intro.id
	var r := Rect2(FIELD_W * 0.5 - 160.0, _intro_y - 10.0 * (1.0 - smoothstep(0.0, 0.25, t)), 320.0, 74.0)
	var cut := 10.0
	var frame := PackedVector2Array([r.position + Vector2(cut, 0), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - cut),
		Vector2(r.end.x - cut, r.end.y), Vector2(r.position.x, r.end.y), r.position + Vector2(0, cut), r.position + Vector2(cut, 0)])
	_hc.draw_colored_polygon(frame, Color(0.03, 0.045, 0.10, 0.88 * a))
	var vv: String = String(_intro.get("variant", ""))
	var edge: Color = VARIANTS[vv].col if vv != "" else Color(1.0, 0.55, 0.35)
	_hc.draw_polyline(frame, Color(edge, 0.8 * a), 1.2, true)
	# the bug itself, small, on the left
	var icon := r.position + Vector2(38.0, 37.0)
	if id == "hive_mother":
		EnemyRig.draw_hive_mother(_hc, icon, 26.0, time_alive, 0.0, false)
	elif id == "thornwing":
		EnemyRig.draw_thornwing(_hc, icon, 50.0, time_alive, 0.0, 0.0, a)
	elif EnemyRig.is_machine(id):
		EnemyRig.draw_machine(_hc, id, icon, 26.0 if _is_boss_id(id) else 46.0, time_alive, 0.0, 0.0, a)
	else:
		EnemyRig.draw_bug(_hc, id, icon, 46.0, time_alive, 0.0, 0.0, 0.0, 1.0, a)
	var head := "NEW VARIANT" if vv != "" else "NEW ENEMY"
	var nm: String = String(StageData.ENEMIES[id].get("name", id.replace("_", " ").capitalize()))   # its real name, as everywhere else (StageIntel.name_of; the card read "Spike" for the Dagger)
	var title := (String(VARIANTS[vv].name).capitalize() + " " + nm) if vv != "" else nm
	var body := String(VARIANTS[vv].desc) if vv != "" else String(StageData.ENEMIES[id].intro)
	_hc.draw_string(title_font, r.position + Vector2(76.0, 20.0), head, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(edge.lightened(0.2), a))
	_hc.draw_string(hud_font, r.position + Vector2(76.0, 38.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, a))
	_hc.draw_multiline_string(hud_font, r.position + Vector2(76.0, 54.0), body, HORIZONTAL_ALIGNMENT_LEFT, 236.0, 11, 2, Color(0.75, 0.82, 0.92, a))

# ------------------------------------------------------------------ speed and cards view

# Game speeds the player has: x1 always, x1.5 once stage 10 is cleared, x2 with the
# speed pack (a store item, save "speed_pack").
func _speeds() -> Array:
	var s := [1.0]
	if stage_unlocked > 10:
		s.append(1.5)
	if _speed_pack:
		s.append(2.0)
	return s

func _cycle_speed() -> void:
	var s := _speeds()
	if s.size() == 1:
		_float_text(Vector2(FIELD_W - 120, HUD_H + 100), "x1.5 unlocks after stage 10", Color(0.75, 0.82, 0.92))
		return
	var i := s.find(game_speed)
	game_speed = s[(i + 1) % s.size()]
	_write_save({"game_speed": game_speed})
	queue_redraw()

# "Your cards": every card picked this run with its picture and level. Pauses the game.
func _toggle_cards() -> void:
	if picking or game_over or stage_cleared or (paused and not _cards_open):
		return
	_cards_open = not _cards_open
	paused = _cards_open
	dragging = false
	drag_id = -1
	for c in _cards_view.get_children():
		c.queue_free()
	_cards_view.visible = _cards_open
	if not _cards_open:
		queue_redraw()
		return
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.6)
	dim.position = Vector2(0, -_safe_top)
	dim.size = get_viewport_rect().size
	dim.gui_input.connect(func(ev): if ev is InputEventMouseButton and ev.pressed: _toggle_cards())
	_cards_view.add_child(dim)
	var box := UIKit.panel(16)
	box.custom_minimum_size = Vector2(FIELD_W - 48, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var title := UIKit.label("YOUR CARDS", 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", title_font)
	v.add_child(title)
	if card_levels.is_empty():
		v.add_child(UIKit.label("No cards yet. Collect gems to level up!", 12, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	# five across, every cell the same size (picture, name on up to two lines, level: gold when at its top),
	# so a full build of twenty-odd cards fits a short phone; more than fits scrolls inside the box
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 6)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for id in card_levels:
		var def: Dictionary = Cards.def(id)
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 1)
		cell.custom_minimum_size = Vector2(76, 0)
		cell.add_child(_card_pic(id, 42.0))
		var nl := UIKit.label(def.name, 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		nl.add_theme_font_size_override("font_size", 11)
		nl.add_theme_constant_override("line_spacing", -2)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(76, 28)
		nl.size = Vector2(76, 28)
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.clip_text = true
		cell.add_child(nl)
		var top: bool = Cards.CARDS.has(id) and Cards.overcharged(card_levels, id)
		var lv_text := "EVOLVED" if Cards.is_evo(id) else "%d / %d" % [int(card_levels[id]), int(def.max)]
		var ll := UIKit.label(lv_text, 10, Color(1.0, 0.82, 0.32) if top else Cards.COLOR[def.rarity], HORIZONTAL_ALIGNMENT_CENTER)
		ll.add_theme_font_size_override("font_size", 11)
		cell.add_child(ll)
		grid.add_child(cell)
	var rows: int = ceili(card_levels.size() / 5.0)
	var grid_h: float = rows * 90.0
	var room: float = FIELD_H - _safe_bot - HUD_H - 170.0
	if grid_h > room:
		var sc := KineticScroll.new()   # the house list (motion phase 3)
		sc.custom_minimum_size = Vector2(0, room)
		sc.set_content(grid)
		grid.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		v.add_child(sc)
	else:
		v.add_child(grid)
	var close := UIKit.gold_button("Back to battle")
	close.custom_minimum_size = Vector2(0, 46)
	close.pressed.connect(_toggle_cards)
	v.add_child(close)
	box.add_child(_padded(v))
	_cards_view.add_child(box)
	box.size = Vector2(FIELD_W - 48, box.get_combined_minimum_size().y)
	box.position = Vector2(24, maxf(HUD_H + 14.0, (FIELD_H - _safe_bot - box.size.y) * 0.46))
	UIKit.pop_in(box)   # the same motion as the pause menu

# ------------------------------------------------------------------ area briefing

# The first time a player reaches a planet (its first stage), a comms message from base
# says where they are; the battle waits until they tap Launch. Save "areas_briefed".
var _brief_panel: Control = null   # the planet briefing while it shows: it holds the fight itself (paused), outside the pause menu

func _maybe_brief() -> void:
	if _preview or run_mode:   # (an Expedition names no planet: no briefing)
		return
	if elite or StageData.area_stage(stage) != 1:
		return
	var ai := StageData.area_index(stage)
	if ai == 0:   # NO BRIEF BEFORE THE FIRST FIGHT (FIRST-HOUR FIXES (i)): "HOLD TO FIRE, DRAG TO FLY" is stage 1's only voice;
		return    # the planet's story is the Campaign map's note "First contact" (the same words were told twice)
	var done: Array = []
	for v in Array(_read_save().get("areas_briefed", [])):
		done.append(int(v))   # the save stores numbers as decimals; compare as whole numbers
	if done.has(ai):
		return
	done.append(ai)
	_write_save({"areas_briefed": done})
	paused = true
	var panel := Control.new()
	panel.size = get_viewport_rect().size
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.7)
	dim.size = panel.size
	panel.add_child(dim)
	var box := UIKit.panel(16)
	box.position = Vector2(30, panel.size.y * 0.5 - 150)
	box.custom_minimum_size = Vector2(FIELD_W - 60, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	# the commander on the line (Luna's portrait, dev198): urgent on the first planet and the
	# Scrap Belt, calm after
	var who := "res://ui/commander_%s.png" % ("urgent" if ai <= 1 else "calm")
	if ResourceLoader.exists(who):
		var face := TextureRect.new()
		face.texture = load(who)
		face.custom_minimum_size = Vector2(0, 110)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(face)
	var tag := UIKit.label("INCOMING TRANSMISSION", 11, Color(1.0, 0.6, 0.4), HORIZONTAL_ALIGNMENT_CENTER)
	tag.add_theme_font_override("font", title_font)
	v.add_child(tag)
	var a: Dictionary = StageData.area(stage)
	var title := UIKit.label(String(a.name).to_upper(), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_font_override("font", title_font)
	v.add_child(title)
	v.add_child(UIKit.label("Planet %d of %d" % [ai + 1, StageData.AREAS.size()], 11, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	var msg := UIKit.label("", 14, Color(0.85, 0.92, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(FIELD_W - 100, 66)
	v.add_child(msg)
	var go := UIKit.gold_button("Launch")
	go.custom_minimum_size = Vector2(0, 46)
	go.pressed.connect(func():
		paused = false
		_brief_panel = null
		panel.queue_free())
	v.add_child(go)
	box.add_child(v)
	panel.add_child(box)
	add_child(panel)
	_brief_panel = panel   # (the phone's Back leaves the briefing alone: _toggle_pause)
	# the message types itself out, like a radio transmission
	var full: String = a.brief
	box.modulate.a = 0.0
	var tw := box.create_tween()
	tw.tween_property(box, "modulate:a", 1.0, 0.25)
	tw.tween_method(func(n: float): msg.text = full.substr(0, int(n)), 0.0, float(full.length()), full.length() * 0.025)

# An upgrade part lying on the field: Luna's icon (parts/<kind>.png) when it arrives,
# else a small faceted shape in the part's colour with a slow turn.
func _draw_part_pickup(p: Vector2, kind: String, a: float) -> void:
	var col: Color = Parts.KINDS[kind].color
	Backdrop.dot(self, p, 13.0, Color(0.0, 0.01, 0.05, 0.55 * a))
	draw_arc(p, 12.0 + sin(time_alive * 5.0) * 1.0, 0.0, TAU, 20, Color(col, 0.8 * a), 1.4, true)
	if _tex.has("part_" + kind):
		draw_texture_rect(_tex["part_" + kind], Rect2(p - Vector2(11, 11), Vector2(22, 22)), false, Color(1, 1, 1, a))
		return
	var sides: int = {"alloy": 4, "cell": 6, "core": 8}[kind]
	var pts := PackedVector2Array()
	for i in sides:
		var ang := time_alive * 1.5 + TAU * i / sides
		pts.append(p + Vector2(cos(ang), sin(ang) * 0.8) * 7.0)
	draw_colored_polygon(pts, Color(col.darkened(0.3), a))
	pts.append(pts[0])
	draw_polyline(pts, Color(col.lightened(0.4), a), 1.2, true)

# Which upgrade parts a dying bug drops (Parts; Rudy: modes and later stages give more
# and rarer parts). Bugs: now and then Alloy Scrap, more often on later stages; from
# planet 3 they can drop a Plasma Cell. Young Hive Mother: Alloy + a Cell. Boss: Alloy,
# 2 Cells, and from stage 20 a 35-60% chance of a Void Core (Boss Rush, when built, is
# the Core mode). Rarer parts only come in on later stages (Rudy, dev115).
# Elite: everything doubles and bugs can drop Cells from the start.
func _part_drops(e: Dictionary, def: Dictionary) -> Array:
	var out: Array = []
	var later: float = clampf(float(stage) / 60.0, 0.0, 1.0)
	if _is_boss(e):
		if e.get("mini", false):
			out = ["alloy", "alloy", "alloy", "cell"]
		else:
			out = ["alloy", "alloy", "alloy", "alloy", "cell", "cell"]
			if stage >= 20 and rng.randf() < 0.35 + 0.25 * later:   # rare parts only on later planets
				out.append("core")
	elif e.type != "spore" and e.type != "clutch":   # (a Hive Mother's clutch is part of her: no parts)
		var tough: bool = int(def.xp_tier) >= 1 or def.has("fire_every")
		if rng.randf() < (0.05 if tough else 0.025) * (1.0 + 1.5 * later):
			out.append("alloy")
		if (stage >= 21 or elite) and rng.randf() < 0.004 + 0.008 * later:
			out.append("cell")
	if elite:
		out.append_array(out.duplicate())
	return out

# bug health for this run: the stage's scaling, Elite, and a promotion trial on top
# THE TWISTS NUMBERS (Promotion.MODS "fx"), applied once the hero s own numbers, the base and the research are in.
# (Until 2026-11-30 Rapid fire, Sharpshooter, Reinforced and Overcharge were set BEFORE the hero s numbers and
# then overwritten by them: those four advantages did nothing.)
var _mods_coins := 1.0
func _mods_late() -> void:
	fire_rate_mult *= Promotion.fx(_mods, "fire_rate")
	damage_mult *= Promotion.fx(_mods, "damage")
	_crit_rate += Promotion.fx_add(_mods, "crit")
	_crit_dmg += Promotion.fx_add(_mods, "crit_dmg")
	pilot_hp_max = maxf(roundf(pilot_hp_max * Promotion.fx(_mods, "hero_hp")), 1.0)
	pilot_hp = pilot_hp_max
	_gem_xp_mult *= Promotion.fx(_mods, "xp")
	_ult_cd /= Promotion.fx(_mods, "ability")
	_mods_coins = Promotion.fx(_mods, "coins")
	_coin_mult *= _mods_coins
	shield = shield_max * clampf(Promotion.fx(_mods, "shield_start"), 0.0, 1.0)
	hull = hull_max * clampf(Promotion.fx(_mods, "hull_start"), 0.05, 1.0)

func _hp_mult() -> float:
	return StageData.hp_mult(stage, false) * (StageData.elite_mult(wave_index) if elite else 1.0) * (Promotion.hp_mult(promo) if promo >= 0 else 1.0) * (Promotion.etrial_hp(int(etrial.step)) if not etrial.is_empty() else 1.0) * Promotion.fx(_mods, "bug_hp") * (Promotion.daily_hp() if daily else 1.0) * (BossRush.hp(wave_index) if boss_rush else 1.0) * (Events.EVENT_HP if event_run else 1.0) * (Runs.ELITE_HP if run_mode and _run_kind() == "elite" else 1.0) * (Runs.step_hp(_run) if run_mode else 1.0) * _no_turret_hp() * _tough() * (Horde.hp(wave_index) if horde else 1.0) * (Events.anomaly_hp({}, stage) if _kit_on else 1.0) * _heat_hp_k

# HORDE: endless waves from your best Standard stage's wave list, every wave tougher and bigger, a boss
# every tenth (horde.gd Horde: the climb, the bosses, the milestones). The wave reached is the score.
static var BOSS_WALL := 1.5   # the planet boss (stage 10, 20, ...): a soft wall (16 g, dev198); a dial for the simulator (SIM_BOSS_WALL)
static var BOSS_HP := 3.4   # (a dial for the simulator: SIM_BOSS_HP) was 2.5 until the visible weak point (WEAK_MULT 2.5, open about a third of the time, Rudy 2026-11-10: "then they need more health so you do not eat through them")    # every boss (dev209); a mini-boss keeps MINI_HP of that (2.5 x 0.48 = 1.2, twice the old 0.6)
static var MINI_HP := 0.48   # (SIM_MINI_HP)
const WRECKER_HOLD_MAX := 6.0   # the Wrecker lets a turret go after this long whatever happens
# a rank trial or an element trial: no stars, no stage unlocks, no drops; the trial pays
func _is_trial() -> bool:
	return promo >= 0 or not etrial.is_empty() or daily or event_run or run_mode or boss_rush or bounty != ""

# A red flash round the screen edge the moment the pilot loses a heart (dev156), fading
# over a third of a second; drawn on the HUD layer so it sits over the whole field.
# (It read inv_t against 1.5 x recovery; since a hit gives 1.0 x recovery, inv_t never reached it and the
# flash never showed. It has its own clock now, set where a hit lands: _hurt_pilot. Sweep 2026-12-02.)
const HURT_EDGE_T := 0.4
func _draw_hurt_edge() -> void:
	if _hurt_edge_t <= 0.0:
		return
	var k: float = smoothstep(0.0, HURT_EDGE_T, _hurt_edge_t)
	if k <= 0.01:
		return
	var red := Color(1.0, 0.22, 0.25, 0.5 * k)
	var clear := Color(1.0, 0.22, 0.25, 0.0)
	var top: float = -_safe_top
	var w := 90.0
	# four gradient bands: dark red at the edge, clear toward the middle
	_hc.draw_polygon(PackedVector2Array([Vector2(0, top), Vector2(FIELD_W, top), Vector2(FIELD_W, top + w), Vector2(0, top + w)]), PackedColorArray([red, red, clear, clear]))
	_hc.draw_polygon(PackedVector2Array([Vector2(0, FIELD_H - w), Vector2(FIELD_W, FIELD_H - w), Vector2(FIELD_W, FIELD_H), Vector2(0, FIELD_H)]), PackedColorArray([clear, clear, red, red]))
	_hc.draw_polygon(PackedVector2Array([Vector2(0, top), Vector2(w, top), Vector2(w, FIELD_H), Vector2(0, FIELD_H)]), PackedColorArray([red, clear, clear, red]))
	_hc.draw_polygon(PackedVector2Array([Vector2(FIELD_W - w, top), Vector2(FIELD_W, top), Vector2(FIELD_W, FIELD_H), Vector2(FIELD_W - w, FIELD_H)]), PackedColorArray([clear, red, red, clear]))

# A boss cannot be hurt until she has fully arrived and can act (Rudy, dev163): the Hive
# Mother (and the young one mid-stage) is untouchable while she descends to her hover height.
func _can_hurt(e: Dictionary) -> bool:
	if e.has("bm") and int(e.bm.n) < 1:
		return false   # SET-PIECES: a Gunner of the firing line is shielded until it has fired its first beam (the line always happens)
	return not _is_boss(e) or (bool(e.get("arrived", false)) and not e.has("dying"))   # nor while she is going down (_boss_defeat_step)

# ---- ENEMY VARIANTS (queue item 17 a, dev172): the same bugs with a twist, mixed in by stage ----
# armoured: a plated shell, nearly double health, slower (trait "armoured": the Lance eats it)
# shielded: a bubble that stops bolts and beams until it breaks (trait "shielded": the Storm)
# booster:  a SUPPORT bug: bugs near it move faster and spit sooner; kill it first (orange aura)
# healer:   a SUPPORT bug: heals bugs near it; kill it first (green aura)
# One roll per bug: the chance rises with the stage, each variant from its own stage on.
const VARIANTS := {
	"armoured": {"from": 6,  "name": "ARMOURED", "col": Color(0.75, 0.78, 0.85), "desc": "Steel bands soak the hits and break off as it weakens."},
	"shielded": {"from": 11, "name": "SHIELDED", "col": Color(0.4, 0.9, 1.0), "desc": "An energy shell takes the hits until it breaks."},
	"booster":  {"from": 16, "name": "BOOSTER",  "col": Color(1.0, 0.6, 0.2), "desc": "Speeds up the enemies around it."},
	"healer":   {"from": 21, "name": "HEALER",   "col": Color(0.4, 1.0, 0.5), "desc": "Mends the enemies around it."},
}
const AURA_R := 120.0
var _variants_seen := {}   # variant -> true once its card showed this run
# THE VANGUARD (2026-11-18, late stages were soft): from stage 31 the first bugs of every wave come armoured or
# shielded, in front of the fast ones, so the front line has to be broken first. All of it by stage 50.
static var VANGUARD := 0.3        # the share of a wave that leads it as a vanguard (a dial for the simulator: SIM_VAN)
var _vanguard := 0                # vanguard bugs still to come this wave

func _roll_variant(e: Dictionary) -> void:
	if not ["scout", "drifter", "spitter", "diver", "mite", "hulk", "rivet", "dart", "cinder", "crust", "spitfire", "comet", "sliver", "geode", "lancer", "spike", "mote", "nimbus", "arcer", "flash", "probe", "bulwark", "gunner", "lancet"].has(String(e.type)) or e.has("hatchling"):
		return
	var pool: Array = []
	for v in VARIANTS:
		if stage >= int(VARIANTS[v].from):
			pool.append(v)
	if pool.is_empty():
		return
	var p: float = clampf(0.06 + 0.006 * (stage - 5), 0.06, 0.32)
	var lead: bool = _vanguard > 0
	if lead:
		_vanguard -= 1
	if not lead and rng.randf() > p:
		return
	var v: String = pool[rng.randi() % pool.size()]
	if lead:
		v = "armoured" if _vanguard % 2 == 0 else "shielded"
	e.variant = v
	match v:
		"armoured":
			e.hp *= 1.9
			e.hp_max *= 1.9
			e.speed = float(e.speed) * 0.85
			e.r = float(e.r) * 1.1
		"shielded":
			e.shield_hp = 0.7 * float(e.hp_max)
			e.shield_max = e.shield_hp
		"booster", "healer":
			e.hp *= 0.85
			e.hp_max *= 0.85
	_meet_variant(v, String(e.type))

# the bug's traits: its kind's plus its variant's (turret "strong vs" bonuses)
func _traits(e: Dictionary) -> Array:
	var t: Array = Array(StageData.ENEMIES[e.type].traits).duplicate()
	match String(e.get("variant", "")):
		"armoured": t.append("armoured")
		"shielded": t.append("shielded")
		"booster", "healer": t.append("support")
	return t

# a shielded bug's bubble takes the hit first; returns what gets through
func _through_shield(e: Dictionary, dmg: float) -> float:
	dmg = _ways_dmg(e, dmg)   # FAMILY WAYS: a crystal warded by a Geode
	var sh: float = float(e.get("shield_hp", 0.0))
	if sh <= 0.0:
		return dmg
	e.shield_hp = sh - dmg
	if float(e.shield_hp) <= 0.0:
		_fx_add("nova", e.pos, float(e.r) * 2.6, 0.3, 0.0, 1.8, Color(0.4, 0.9, 1.0))
		Sfx.play("shield")
		return -float(e.shield_hp)
	_fx_add("impact", e.pos + Vector2(0, -float(e.r) * 0.6), 20.0, 0.15, rng.randf() * TAU, 1.4, Color(0.5, 0.95, 1.0))
	return 0.0

# support bugs: boosters speed up and healers patch every bug in their aura (each frame)
func _update_auras(delta: float) -> void:
	for e in enemies:
		var v := String(e.get("variant", ""))
		if v != "booster" and v != "healer":
			continue
		for o in enemies:
			if o == e or o.pos.distance_to(e.pos) > AURA_R:
				continue
			if v == "booster":
				o.boost_t = 0.25
			elif o.hp < o.hp_max and not _is_boss(o):
				o.hp = minf(float(o.hp) + 0.04 * float(o.hp_max) * delta, float(o.hp_max))
				if rng.randf() < delta * 1.5:
					zaps.append({"a": e.pos, "b": o.pos, "life": 0.18, "seed": rng.randf() * 100.0, "col": Color(0.4, 1.0, 0.5)})

func _draw_variant(e: Dictionary, size: float) -> void:
	# each variant shows ON the bug, not as a ring round it (Rudy, dev209 playtest)
	var v := String(e.get("variant", ""))
	if v == "":
		return
	var col: Color = VARIANTS[v].col
	var ang: float = float(e.get("tilt_s", 0.0))
	match v:
		"armoured":
			# curved steel bands across its back, like an armadillo shell (the bug is drawn head
			# down, so the bands lie across the picture); one falls off per third of its health,
			# and the last cracks before it goes
			var k: float = clampf(float(e.hp) / maxf(float(e.hp_max), 1.0), 0.0, 1.0)
			var plates: int = ceili(k * 3.0 - 0.001)
			var bw: float = size * 0.27
			var bh: float = size * 0.085
			draw_set_transform(e.pos, ang, Vector2.ONE)
			if _p2.has("armour_plate_0"):   # ONE of Luna s steel plates as a small badge on its shoulder (Rudy: nothing big over the enemies; the steel cast on the body already says armoured); it flickers when the next third is about to go
				var pt: Texture2D = _p2["armour_plate_0"]
				var pw: float = size * 0.44
				var ph2: float = pw * pt.get_height() / pt.get_width()
				var weak: bool = fmod(k * 3.0, 1.0) > 0.0 and fmod(k * 3.0, 1.0) < 0.5
				var sh2: float = (0.65 + 0.35 * absf(sin(time_alive * 9.0))) if weak else 1.0
				draw_texture_rect(pt, Rect2(-pw * 0.5, -size * 0.3 - ph2 * 0.5, pw, ph2), false, Color(1.6, 1.6, 1.7, 0.9 * sh2))
				plates = 0   # (the code bands below draw nothing; the count for the break-off is taken again)
			for i in plates:
				var y: float = (float(i) - 1.0) * size * 0.15 - size * 0.04
				var top := PackedVector2Array()
				var bot := PackedVector2Array()
				for j in 9:
					var u: float = float(j) / 8.0 * 2.0 - 1.0
					var bulge: float = (1.0 - u * u) * size * 0.05
					top.append(Vector2(u * bw, y - bh * 0.5 - bulge))
					bot.append(Vector2(u * bw * 0.92, y + bh * 0.5 - bulge * 0.6))
				var poly := PackedVector2Array(top)
				for j in range(bot.size() - 1, -1, -1):
					poly.append(bot[j])
				draw_colored_polygon(poly, Color(0.34, 0.37, 0.44, 0.95))
				draw_polyline(top, Color(0.85, 0.89, 0.96, 0.85), 1.4, true)    # the top edge catches the light
				draw_polyline(bot, Color(0.1, 0.11, 0.14, 0.9), 1.0, true)      # its shadow edge
				Backdrop.dot(self, top[0].lerp(bot[0], 0.5), 1.3, Color(0.8, 0.84, 0.92))
				Backdrop.dot(self, top[8].lerp(bot[8], 0.5), 1.3, Color(0.8, 0.84, 0.92))
				if i == plates - 1 and fmod(k * 3.0, 1.0) > 0.0 and fmod(k * 3.0, 1.0) < 0.5:
					draw_polyline(PackedVector2Array([Vector2(-bw * 0.4, y - bh * 0.5), Vector2(-bw * 0.1, y + bh * 0.1), Vector2(bw * 0.15, y - bh * 0.3), Vector2(bw * 0.35, y + bh * 0.5)]), Color(0.05, 0.05, 0.07, 0.95), 1.2, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			plates = ceili(k * 3.0 - 0.001)
			var was: int = int(e.get("plates", 3))
			if plates < was:
				e.plates = plates
				_burst(e.pos, size * 0.3, Color(0.75, 0.8, 0.9), 6)   # a band breaks off
		"shielded":
			var sh: float = float(e.get("shield_hp", 0.0))
			if sh > 0.0:
				# an energy shell with a hex pattern and a bright rim along its top
				var k: float = sh / maxf(float(e.get("shield_max", 1.0)), 1.0)
				var r := size * 0.72
				var flick: float = 0.85 + 0.15 * sin(time_alive * 9.0 + float(e.ph))
				if _p2.has("shield_bubble"):   # Luna s hex bubble (its rim is 0.88 of the picture), flickering, dimmer as the shield weakens
					var bw2: float = r * 2.0 / 0.88
					draw_set_transform(e.pos, 0.15 * sin(time_alive * 0.8 + float(e.ph)), Vector2.ONE)
					draw_texture_rect(_p2["shield_bubble"], Rect2(-bw2 * 0.5, -bw2 * 0.5, bw2, bw2), false, Color(1, 1, 1, (0.3 + 0.25 * k) * flick))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
					r = -1.0
				if r > 0.0:
					Backdrop.dot(self, e.pos, r, Color(col, (0.06 + 0.06 * k) * flick))
					for i in 7:
						var hc: Vector2 = e.pos if i == 0 else e.pos + Vector2.from_angle(float(i) * TAU / 6.0 + 0.5) * r * 0.52
						var hp := PackedVector2Array()
						for j in 7:
							hp.append(hc + Vector2.from_angle(float(j) * TAU / 6.0) * r * 0.25)
						draw_polyline(hp, Color(col, (0.12 + 0.2 * k) * flick), 1.0, true)
					draw_arc(e.pos, r, 0.0, TAU, 40, Color(col, (0.3 + 0.35 * k) * flick), 1.4, true)
					draw_arc(e.pos, r, PI * 1.12, PI * 1.88, 16, Color(col.lightened(0.5), 0.6 * k + 0.2), 2.4, true)
		"booster":
			# orange speed chevrons above it, and links to the bugs it is speeding up
			for i in 3:
				var cy: float = e.pos.y - size * 0.55 - float(i) * 6.0 - fmod(time_alive * 18.0, 6.0)
				var ca: float = 0.85 - 0.25 * float(i)
				draw_polyline(PackedVector2Array([Vector2(e.pos.x - 6, cy + 4), Vector2(e.pos.x, cy - 1), Vector2(e.pos.x + 6, cy + 4)]), Color(col, ca), 2.0, true)
			for o in enemies:
				if o != e and float(o.get("boost_t", 0.0)) > 0.0 and o.pos.distance_to(e.pos) <= AURA_R:
					draw_line(e.pos, o.pos, Color(col, 0.35), 1.0, true)
		"healer":
			# a green cross above it that breathes (its green zaps show who it mends)
			var pulse: float = 0.5 + 0.5 * sin(time_alive * 4.0)
			var cc := Vector2(e.pos.x, e.pos.y - size * 0.6)
			var arm: float = 5.0 + 1.5 * pulse
			draw_rect(Rect2(cc.x - arm, cc.y - 2.0, arm * 2.0, 4.0), Color(col, 0.75 + 0.25 * pulse))
			draw_rect(Rect2(cc.x - 2.0, cc.y - arm, 4.0, arm * 2.0), Color(col, 0.75 + 0.25 * pulse))
	# the shield bar over the health bar
	if v == "shielded" and float(e.get("shield_hp", 0.0)) > 0.0:
		var w := size * 0.9
		draw_rect(Rect2(e.pos.x - w * 0.5, e.pos.y - size * 0.6 - 5.0, w * clampf(float(e.shield_hp) / float(e.shield_max), 0.0, 1.0), 3), Color(0.4, 0.9, 1.0))

# ---- status effects that SHOW on the bug (Rudy, dev209 playtest) ----
# Ice: the bug turns icy blue as it slows, frost crystals sit on it, and a frozen bug is an
# ice block. Fire: it glows red-orange and flames lick up off it. Burning patches flicker
# where a burning bug died (Afterburn overcharged).

func _status_tint(e: Dictionary) -> Color:
	var t := Color.WHITE
	if float(e.get("freeze_t", 0.0)) > 0.0:
		t = Color(0.62, 0.88, 1.35)
	elif float(e.get("slow_t", 0.0)) > 0.0:
		var k: float = clampf(float(e.get("slow", 0.0)) / 0.45, 0.35, 1.0)
		t = t.lerp(Color(0.62, 0.86, 1.25), k)
	if float(e.get("burn_t", 0.0)) > 0.0:
		var f: float = 0.88 + 0.12 * sin(time_alive * 18.0 + float(e.ph))
		t = Color(t.r * 1.28 * f, t.g * 0.8, t.b * 0.6)
	if String(e.get("variant", "")) == "armoured":
		t = Color(t.r * 0.74, t.g * 0.78, t.b * 0.88)   # a steel cast under its plates
	return t

func _draw_status(e: Dictionary, size: float) -> void:
	var frozen: bool = float(e.get("freeze_t", 0.0)) > 0.0
	var slowed: bool = float(e.get("slow_t", 0.0)) > 0.0
	if (frozen and _p1.has("bug_frozen")) or (slowed and not frozen and _p1.has("bug_chilled")):
		# Luna s ice: a frost ring on a slowed bug, a block of ice round a frozen one
		var it: Texture2D = _p1["bug_frozen"] if frozen else _p1["bug_chilled"]
		var iw: float = size * (1.25 if frozen else 1.35)
		draw_set_transform(e.pos, float(e.ph) * 7.0, Vector2.ONE)
		draw_texture_rect(it, Rect2(-iw * 0.5, -iw * 0.5, iw, iw), false, Color(1, 1, 1, 0.8 if frozen else 0.75))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif frozen or slowed:
		# frost crystals round the body: a few while slowed, a full crust when frozen
		var n: int = 8 if frozen else (2 + int(clampf(float(e.get("slow", 0.0)) / 0.15, 1.0, 3.0)))
		var ph: float = float(e.ph) * 7.0
		for i in n:
			var a: float = ph + float(i) * TAU / float(n)
			var dir := Vector2.from_angle(a)
			var at: Vector2 = e.pos + dir * size * (0.3 if frozen else 0.34)
			var ln: float = size * (0.2 if frozen else 0.13) * (0.8 + 0.4 * fmod(float(i) * 0.37 + ph, 1.0))
			var side := dir.orthogonal() * ln * 0.32
			var pts := PackedVector2Array([at - dir * ln * 0.25, at + side, at + dir * ln, at - side])
			draw_colored_polygon(pts, Color(0.86, 0.96, 1.0, 0.8 if frozen else 0.65))
			draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), Color(0.45, 0.75, 1.0, 0.8), 1.0, true)
		if frozen:
			# the ice block: a pale shell over the body with a glint across it
			Backdrop.dot(self, e.pos, size * 0.44, Color(0.72, 0.9, 1.0, 0.22))
			draw_arc(e.pos, size * 0.44, 0.0, TAU, 28, Color(0.85, 0.96, 1.0, 0.55), 1.5, true)
			draw_line(e.pos + Vector2(-size * 0.2, -size * 0.26), e.pos + Vector2(size * 0.04, -size * 0.34), Color(1, 1, 1, 0.7), 2.0, true)
	if float(e.get("burn_t", 0.0)) > 0.0 and _p1.has("bug_burning_0"):
		_p1_frames("bug_burning", e.pos, size * 1.5, time_alive * 9.0 + float(e.ph), 0.95, float(e.ph) * 5.0)
	elif float(e.get("burn_t", 0.0)) > 0.0:
		# flames licking up off the bug: four tongues that flicker and sway
		for i in 4:
			var a: float = PI + float(i) * PI / 3.0 + 0.3 * sin(float(e.ph) + float(i))
			var base: Vector2 = e.pos + Vector2(cos(a) * size * 0.3, sin(a) * size * 0.16 - size * 0.02)
			var h: float = size * (0.24 + 0.1 * sin(time_alive * 14.0 + float(i) * 2.1 + float(e.ph)))
			_flame(base, h, size * 0.09, sin(time_alive * 9.0 + float(i)) * size * 0.05, 1.0)

# one flame tongue: a teardrop rising from `base`, orange outside, yellow inside
func _flame(base: Vector2, h: float, w: float, sway: float, a: float) -> void:
	var tip: Vector2 = base + Vector2(sway, -h)
	var outer := PackedVector2Array([base + Vector2(-w, 0), base + Vector2(-w * 0.6, -h * 0.45) + Vector2(sway * 0.4, 0), tip,
		base + Vector2(w * 0.6, -h * 0.45) + Vector2(sway * 0.4, 0), base + Vector2(w, 0), base + Vector2(0, w * 0.7)])
	draw_colored_polygon(outer, Color(1.0, 0.42, 0.1, 0.75 * a))
	var ih: float = h * 0.55
	var itip: Vector2 = base + Vector2(sway * 0.6, -ih)
	var inner := PackedVector2Array([base + Vector2(-w * 0.5, 0), itip, base + Vector2(w * 0.5, 0), base + Vector2(0, w * 0.4)])
	draw_colored_polygon(inner, Color(1.0, 0.88, 0.35, 0.85 * a))

func _update_fire_patches(delta: float) -> void:
	if _fire_patches.is_empty():
		return
	var live: Array = []
	for fp in _fire_patches:
		fp.life = float(fp.life) - delta
		if float(fp.life) <= 0.0:
			continue
		for o in enemies:
			if o.type != "spore" and o.pos.distance_to(fp.pos) < float(fp.r):
				if fp.has("by") and (float(o.get("burn_t", 0.0)) <= 0.0 or float(o.get("burn_dps", 0.0)) <= (0.004 if _is_boss(o) else 0.05) * float(o.hp_max)):
					o["burn_by"] = String(fp.by)   # SIGNATURE POWERS: Ember's burning ground goes under her signature's row
					o["burn_by_t"] = time_alive + 1.3
				_ignite(o, 1.2, (0.004 if _is_boss(o) else 0.05) * float(o.hp_max))   # (2026-12-03: it no longer cools a hotter fire every frame, Firestorm's 17% to 5%; a boss 0.4% like Afterburn, was 1%)
		live.append(fp)
	_fire_patches = live

# four painted frames of one fire (Luna pack 1), played in a loop, each fading into the next
func _p1_frames(name: String, at: Vector2, w: float, clock: float, a: float, rot: float = 0.0) -> void:
	var i: int = int(floor(clock)) % 4
	var f: float = clock - floor(clock)
	draw_set_transform(at, rot, Vector2.ONE)
	var r := Rect2(-w * 0.5, -w * 0.5, w, w)
	draw_texture_rect(_p1["%s_%d" % [name, i]], r, false, Color(1, 1, 1, a))
	draw_texture_rect(_p1["%s_%d" % [name, (i + 1) % 4]], r, false, Color(1, 1, 1, a * f))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_fire_patches() -> void:
	for fp in _fire_patches:
		var k: float = clampf(float(fp.life) / float(fp.max), 0.0, 1.0)
		var a: float = minf(1.0, k * 3.0)
		var c: Vector2 = fp.pos
		var r: float = float(fp.r)
		if _p1.has("fire_patch_0"):   # the fire is 0.8 of her frame
			_p1_frames("fire_patch", c, r * 2.5, time_alive * 7.0 + float(fp.ph) * 4.0, a, float(fp.ph))
			continue
		draw_set_transform(c, 0.0, Vector2(1.0, 0.45))
		Backdrop.dot(self, Vector2.ZERO, r, Color(1.0, 0.35, 0.08, 0.16 * a))
		Backdrop.dot(self, Vector2.ZERO, r * 0.6, Color(1.0, 0.6, 0.15, 0.18 * a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# flames of uneven size, scattered over the patch, each on its own flicker (not a tidy row)
		for i in 6:
			var u: float = fmod(float(i) * 0.618 + float(fp.ph), 1.0)
			var x: float = (u * 2.0 - 1.0) * r * 0.75
			var y: float = sin(float(i) * 2.3 + float(fp.ph)) * r * 0.16
			var h: float = r * (0.18 + 0.28 * fmod(float(i) * 0.41 + float(fp.ph), 1.0) + 0.12 * sin(time_alive * (9.0 + float(i)) + float(i) * 1.7)) * a
			_flame(c + Vector2(x, y), h, r * (0.08 + 0.06 * u), sin(time_alive * 6.0 + float(i) * 1.3) * 4.0, a * (0.7 + 0.3 * u))

# ASCEND (Epic and up): the run starts with the hero's own card at level 1, as if it were the
# first pick (it shows on the HUD card row and its next levels come up in the picks as usual)
func _start_hero_card() -> void:
	var id := Cards.hero_card(_hero_id)
	if id == "" or int(card_levels.get(id, 0)) > 0:
		return
	card_levels[id] = 1
	match id:
		"rook_twin": _twin_every = 4
		"sparks_weld": _weld_count += 1
		"frost_freeze": _freeze_level += 1
		"hollow_phase": pierce_level += 1
		"nyx_mark":   # as a level-1 pick: crit rate and crit damage
			_crit_rate += 0.08
			_crit_dmg += 0.15
		"ember_burn": _burn_level += 1
		_:
			_hk_card(id, 1)   # the second six

# ------------------------------------------------------------------ RUNNERS + the wave patch (2026-11-10)
# The sweep in REVIEW-2026-11-10.md: bug health alone is a knife edge (untouched, or a wall). So
# pressure comes from something to CHASE instead. A RUNNER is a small bug that streaks straight down
# one lane for the base. A gold lane lights up a second before it comes, so there is time to get
# under it. Caught: a burst of coins and gem XP. Missed: it chips the shield (RUNNER_DMG, small on
# purpose). To keep those chips from adding up to a lost stage, every cleared wave patches the
# shield a little (WAVE_PATCH).
const RUNNER_FROM := 3          # first stage with runners
const RUNNER_WARN := 1.1        # seconds the lane shows before the runner
const RUNNER_SPEED := 165.0
const RUNNER_HP := 2.4          # stage-1 health (a Scout has 1.6)
const RUNNER_DMG := 6.0
const WAVE_PATCH := 0.0         # the shield no longer mends by itself after a wave (Rudy 2026-11-17: defending it IS the challenge); only a Repair Bay on the base or a card brings it back
var _runner_due: Array = []     # seconds from now, one per runner still to come this wave
var _lanes: Array = []          # {x, t}: lanes lit, counting down to the runner

func _runners_for(stage_n: int, wave_n: int) -> int:
	if stage_n < RUNNER_FROM or wave_n < 1:
		return 0
	return 1 + (1 if stage_n >= 11 else 0) + (1 if stage_n >= 31 and wave_n >= 3 else 0)

func _plan_runners() -> void:
	if _preview:
		return
	_runner_due.clear()
	for i in _runners_for(stage, wave_index):
		_runner_due.append(rng.randf_range(3.0, 7.0) + 5.0 * i)

func _update_runners(delta: float) -> void:
	for i in _runner_due.size():
		_runner_due[i] = float(_runner_due[i]) - delta
	while not _runner_due.is_empty() and float(_runner_due[0]) <= 0.0:
		_runner_due.pop_front()
		if wave_queue.is_empty() and enemies.is_empty():
			continue   # the wave is over: no straggler holds it open
		_lanes.append({"x": rng.randf_range(50.0, FIELD_W - 50.0), "t": RUNNER_WARN * _warn_mult})
		Sfx.play("lane")
		if not _seen.has("runner"):   # the first one ever: say what the lane means (taught once SHOWN: _announce)
			_announce("runner", [[Vector2(FIELD_W * 0.5, 128.0), "RUNNER! Catch it in its lane", Color(1.0, 0.85, 0.4)]], "runner")
	var keep: Array = []
	for l in _lanes:
		l.t = float(l.t) - delta
		if float(l.t) > 0.0:
			keep.append(l)
			continue
		# a runner of the planet's family, or of the one before while it fades out (StageData.family_mix)
		var rfm: Array = StageData.family_mix(stage)
		var rfam: int = int(rfm[0]) if rng.randf() < float(rfm[1]) else maxi(int(rfm[0]) - 1, 0)
		if stage > StageData.MIX_ALL_FROM:
			rfam = rng.randi() % StageData.FAMILY_ROLES.size()   # the endgame: any family
		var kind: String = StageData.family_unit_at(rfam, "scout", stage)
		if kind == "":
			kind = "scout"
		if run_mode:
			kind = Runs.runner_kind(_run, rng)   # an Expedition: a runner of the families the run rolled
		var e := _make_enemy(kind, Vector2(float(l.x), 30.0))
		e.erase("variant")
		e.runner = true
		e.hp = RUNNER_HP * _hp_mult()
		e.hp_max = e.hp
		e.speed = RUNNER_SPEED
		e.shield_hp = 0.0
		enemies.append(e)
	_lanes = keep

# the lane (under the bugs): a faint gold strip, dashes running down it, chevrons at the top
func _draw_lanes() -> void:
	for l in _lanes:
		var k: float = 1.0 - float(l.t) / (RUNNER_WARN * _warn_mult)
		var x: float = float(l.x)
		var gold := Color(1.0, 0.82, 0.3)
		if _p2.has("lane"):   # Luna s lane of gold light, its arrows running DOWN the screen, brighter as the runner nears
			draw_set_transform(Vector2(x, BASE_Y - 150.0), 0.0, Vector2.ONE)
			_p1_strip(_p2["lane"], BASE_Y - 150.0 - HUD_H, 46.0, time_alive * 240.0, Color(1, 1, 1, 0.45 + 0.5 * clampf(k, 0.0, 1.0)), 40.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		draw_rect(Rect2(x - 15.0, HUD_H, 30.0, BASE_Y - 150.0 - HUD_H), Color(gold, 0.05 + 0.06 * k))
		var off: float = fmod(time_alive * 260.0, 36.0)
		var y: float = HUD_H + off
		while y < BASE_Y - 160.0:
			draw_line(Vector2(x, y), Vector2(x, y + 14.0), Color(gold, 0.3 + 0.4 * k), 2.0)
			y += 36.0
		for c in 2:
			var cy: float = HUD_H + 26.0 + c * 12.0 + sin(time_alive * 10.0) * 2.0
			draw_polyline(PackedVector2Array([Vector2(x - 9.0, cy - 6.0), Vector2(x, cy + 3.0), Vector2(x + 9.0, cy - 6.0)]), Color(gold, 0.9), 2.5, true)

# a MARKED bug (every hit on it is a crit): Luna s reticle on it, small, slowly turning, red-pink.
# Nothing showed on a marked bug before effects pack 2; without the picture nothing is drawn still.
func _draw_mark(e: Dictionary, size: float) -> void:
	var mt: float = float(e.get("mark_t", 0.0))
	if mt <= 0.0 or not _p2.has("mark"):
		return
	var w: float = clampf(size * 0.75, 20.0, 80.0) * (1.0 + 0.05 * sin(time_alive * 6.0 + float(e.ph)))
	draw_set_transform(e.pos, time_alive * 0.9 + float(e.ph), Vector2.ONE)
	draw_texture_rect(_p2["mark"], Rect2(-w * 0.5, -w * 0.5, w, w), false, Color(1.0, 0.25, 0.4, 0.75 * clampf(mt / 0.3, 0.0, 1.0)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# THE TWO ELEMENT EFFECTS THAT SHOWED NOTHING ON THE BUG (2026-11-30, REVIEW-elements.md). Ice, fire, the dark
# mark, ink and ghost-flame all show; the energy beam BUILDING UP on a bug (Rook s ramp, Orbit s focus) and
# the void DRAIN did not. Energy: a thin ring in his colour closes round the bug as the beam builds, bright
# when full. Void: a few motes of his colour run from the bug to the hero while it is being drained.
func _draw_elem_signs(e: Dictionary, size: float) -> void:
	var n: int = int(e.get("ramp", 0))
	if n > 1 and time_alive - float(e.get("ramp_at", -9.0)) < float(_weapon().get("ramp_hold", 0.6)):
		var w: Dictionary = _weapon()
		var top: int = (int(w.get("focus_max", 10)) + int(_steps.get("focus_add", 0))) if (_stream_fx == "focus" and not w.has("ramp_hit")) else (int(w.get("ramp_max", 6)) + int(_steps.get("ramp_max_add", 0)))
		var k: float = clampf(float(n) / float(maxi(top, 1)), 0.0, 1.0)
		var rc: Color = Color(Shots.colours(_shot_key)[1]).lerp(Color.WHITE, 0.35 if k >= 1.0 else 0.0)
		draw_arc(e.pos, size * 0.56, -PI * 0.5, -PI * 0.5 + TAU * k, 4 + int(28.0 * k), Color(rc, 0.55 + 0.4 * k), 3.0 if k >= 1.0 else 2.0, true)
	var da: float = time_alive - float(e.get("drain_at", -9.0))
	if da < 0.3:
		var dc: Color = Color(Shots.colours(_shot_key)[1]).lerp(Color.WHITE, 0.3)
		for i in 3:
			var f: float = fposmod(time_alive * 1.9 + float(i) / 3.0 + float(e.ph), 1.0)
			draw_circle(Vector2(e.pos).lerp(soldier_pos, f), 2.6 - 1.2 * f, Color(dc, (0.85 - 0.6 * f) * (1.0 - da / 0.3)))

# on the bug: gold streaks trailing behind it (it is moving down the screen, so they trail up)
func _draw_runner(e: Dictionary, size: float) -> void:
	if not e.has("runner"):
		return
	var gold := Color(1.0, 0.82, 0.3)
	if _p2.has("runner_streak"):   # Luna s comet tail: the bug at its foot, the streaks streaming up behind it, flickering
		var st: Texture2D = _p2["runner_streak"]
		var sw: float = size * 1.5
		var sh: float = sw * st.get_height() / st.get_width() * (1.0 + 0.08 * sin(time_alive * 23.0 + float(e.ph)))
		draw_texture_rect(st, Rect2(e.pos.x - sw * 0.5, e.pos.y + size * 0.25 - sh, sw, sh), false, Color(1, 1, 1, 0.9))
		return
	# long streaks behind it, bright near the bug and fading out
	for i in 3:
		var dx: float = (i - 1) * size * 0.3
		var top: float = -size * 0.3
		var length: float = size * (2.6 if i == 1 else 1.7)
		draw_line(e.pos + Vector2(dx, top), e.pos + Vector2(dx, top - length * 0.5), Color(gold, 0.85), 3.0, true)
		draw_line(e.pos + Vector2(dx, top - length * 0.5), e.pos + Vector2(dx, top - length), Color(gold, 0.3), 3.0, true)
	# a chevron in front of it, pointing where it is going
	var cy: float = size * 0.62 + sin(time_alive * 14.0) * 2.0
	draw_polyline(PackedVector2Array([e.pos + Vector2(-size * 0.3, cy - size * 0.2), e.pos + Vector2(0, cy), e.pos + Vector2(size * 0.3, cy - size * 0.2)]), gold, 3.0, true)

func _runner_caught(e: Dictionary) -> void:
	_runners_caught += 1
	Sfx.play("caught")
	_pod_ping("radar")
	if _radar_heal and shield < shield_max:
		shield = minf(shield + shield_max * 0.03, shield_max)
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	var worth: float = (4.0 + 0.4 * stage) * (2.0 if _base_perks.has("radar") else 1.0)   # Radar Lv.5: a caught runner pays double
	for i in 4:
		gems.append({"pos": e.pos + Vector2(rng.randf_range(-14, 14), rng.randf_range(-8, 8)), "tier": 0, "coin": true, "life": 16.0,
			"value": worth / 4.0, "vel": Vector2(rng.randf_range(-70, 70), rng.randf_range(-110, -40))})
	if not _rc_on:   # (an Expedition: no XP gems)
		gems.append({"pos": e.pos, "tier": 2, "life": 16.0, "vel": Vector2(0, -60)})
	hitstop = maxf(hitstop, 0.05)

func _wave_patch() -> void:
	_pod_ping("repair_bay")
	_pod_ping("medbay")
	var low: bool = _base_perks.has("repair_bay") and hull < hull_max * 0.5   # read ONCE, as the wave ends: the hull repair used to lift it past half before the shield's turn (night round 5)
	if _wave_coins:   # Rich Seam overcharged: the Refinery throws up a pile of coins
		var from := Backdrop.core_eye(FIELD_W, BASE_Y) + Vector2(0, -DOME_RY)
		for i in 5:
			gems.append({"pos": from + Vector2(rng.randf_range(-40, 40), rng.randf_range(-10, 10)), "tier": 0, "coin": true, "life": 16.0,
				"value": (6.0 + 0.5 * stage) / 5.0, "vel": Vector2(rng.randf_range(-90, 90), rng.randf_range(-160, -70))})
	# the Repair Bay mends the hull too, the Med Bay the hero (Base)
	if _base_repair > 0.0 and hull < hull_max:
		hull = minf(hull + hull_max * _base_repair * (2.0 if low else 1.0), hull_max)
	if _base_heal > 0.0 and pilot_hp < pilot_hp_max:   # the Med Bay mends the hero after a wave; nothing else does (Rudy 2026-11-17: his health not coming back IS the challenge; the Field Medic card is the way to earn it)
		pilot_hp = minf(pilot_hp + pilot_hp_max * _base_heal, pilot_hp_max)
	if shield >= shield_max or shield_max <= 0.0:
		return
	var add: float = shield_max * (WAVE_PATCH + _base_repair * (2.0 if low else 1.0))
	if add <= 0.0:
		return
	shield = minf(shield + add, shield_max)
	_float_text(Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY - 16.0), "SHIELD +%d" % roundi(add), Color(0.4, 0.9, 1.0))

# ------------------------------------------------------------------ HERO ABILITIES (2026-11-10)
# One big move per hero on a cooldown (fired by a tap on the core since the CORE TAP merge, 2026-12-04; it was a
# button bottom left): the thing that makes six heroes six ways to play. Open once stage ABILITY_FROM is cleared. The
# cooldown shortens with his rarity step (Heroes.ability_cd). AUTO taps the core too, late and only on a crowd or a boss.
const ABILITY_FROM := 0   # (was 2: the button was there but locked on stages 1-2; since 2026-12-02 it works from the start and stage 1 teaches it, _lesson)
var _ult_cd := 40.0       # the full cooldown
var _ult_t := 12.0        # seconds until it is ready (a run starts with a short wait)
var _ult_live := 0.0      # Rook / Hollow: seconds of the effect left
var _ult_flash := 0.0     # the moment he fires: a ring breaks off the core's inner ring (CORE TAP)
var _runners_caught := 0

func _ability_open() -> bool:
	return (stage_unlocked > ABILITY_FROM or DevTools.on) and bounty != "no_ability"

# THE MEASURE FOR A HERO S OWN MOVES (2026-11-30): his ability, his signature ring, a wingmate s assist. One pistol shot of his
# damage, whatever weapon he carries: each hero has ONE weapon now, and measured in its own shots a launcher hero s ability
# hit five times as hard as a twin-pistol hero s (REVIEW-heroes-twelve.md).
const HERO_UNIT := 0.8
func _hero_unit() -> float:
	return HERO_UNIT * damage_mult

func _bolt_dmg() -> float:
	return float(WEAPONS[weapon_id].damage) * damage_mult

func _ult_hit(e: Dictionary, dmg: float) -> void:
	if not _can_hurt(e):
		return
	dmg *= _elem_mult
	e.hp -= dmg
	e.hit_t = HIT_FLINCH_T
	stat_pilot_dmg += dmg
	_count_dmg("hero", dmg, e)
	_show_dmg(e, dmg, true, _elem_mult)

# an outright kill (Execute, Firestorm on a spore): _ult_hit takes the element first, so on a planet that resists
# the hero "health + 1" came out at x0.9 and the enemy lived on with a tenth of its health (sweep 2026-12-02)
func _ult_kill(e: Dictionary) -> void:
	_ult_hit(e, (float(e.hp) + 1.0) / maxf(_elem_mult, 0.01))

func _update_ability(delta: float) -> void:
	var was_ult: float = _ult_t
	_ult_t = maxf(_ult_t - delta, 0.0)
	_core_hero_pop(was_ult, delta)   # CORE TAP: the inner ring pops as it fills
	_ult_live = maxf(_ult_live - delta / _hc_long, 0.0)   # (Long Burst, a hero chip: it runs longer)
	_ult_flash = maxf(_ult_flash - delta * 2.0, 0.0)
	# AUTO: it waits for a crowd or a boss, and is a second late; then it taps the core (CORE TAP: the base layer joins if ready)
	if auto_on and not dragging and _ult_t <= 0.0 and _ability_open():
		var boss := false
		for e in enemies:
			boss = boss or (_is_boss(e) and e.get("arrived", false))
		if boss or enemies.size() >= 6:
			_ai_ult -= delta
			if _ai_ult <= 0.0:
				if _preview:
					_use_ability()   # (the Try window: as before the merge, no base there)
				else:
					_core_tap()
		else:
			_ai_ult = 1.0
var _ai_ult := 1.0

func _use_ability() -> void:
	if not _ability_open():
		_float_text(_core_eye() + Vector2(0, -54), "Off for this bounty" if bounty == "no_ability" else "Unlocks after stage %d" % ABILITY_FROM, Color(0.75, 0.82, 0.92))
		return
	if _ult_t > 0.0 or paused or picking or game_over or stage_cleared or _outro_t >= 0.0:
		return
	_ult_t = _ult_cd
	_ai_ult = 1.0
	_ult_flash = 1.0
	_abilities_used += 1
	_buzz(30)
	_ability_effect(_hero_id, false)
	if _ks_on("C-a"):
		_ks_overclock = KS_OVERCLOCK_T   # the Research Tree: Overclock (the drone, not the ability, gets faster)
	_aura7_start = time_alive   # Luna s aura round him (job 7): his cast, or the whole of a timed move
	_aura7_end = time_alive + maxf(1.0, _ult_live if _timed_move(_hero_id) else 0.0)
	if _rig_view:
		_rig_view.cast()   # his ability pose

# WINGMATE (2026-11-10; IDEAS-2026-11-10.md 6): a second hero you own rides along as support
# (Heroes.wing). He lends his passive at half strength (Heroes.stats) and fires his own ability by
# himself every WING_CD seconds when there is a crowd or a boss. It makes a roster worth owning.
const WING_CD := 55.0
var _wing_id := ""
var _wing_t := 25.0
var _ult_kind := ""       # "volley" or "phase" while _ult_live runs
var _ult_ups := 0         # the duty hero s ability upgrades (0-3)
var _wing_ups := 0        # the wingmate s
var _live_ups := 0        # the upgrades of whoever started the Volley / Phase Storm now running

func _update_wing(delta: float) -> void:
	if _wing_id == "" or not _ability_open():
		return
	_wing_t = maxf(_wing_t - delta, 0.0)
	if _wing_t > 0.0:
		return
	var boss := false
	for e in enemies:
		boss = boss or (_is_boss(e) and e.get("arrived", false))
	if boss or enemies.size() >= 4:
		if _ult_live > 0.0 and _timed_move(_wing_id):   # a timed move is running (the duty hero's Phase Storm, Volley...): his assist waits
			return   # for it to end instead of cutting it short (it ended Out of Phase mid-move, sweep 2026-12-02)
		_wing_t = WING_CD
		_ability_effect(_wing_id, true)

# an ability that runs for a while on _ult_live / _ult_kind (only one such move can run at a time): Rook's Volley
# (and any hero without his own branch in _ability_effect), Hollow's Phase Storm, Orbit's Night Watch, Mirage's Mirror Image
static func _timed_move(hid: String) -> bool:
	return Heroes.timed_ability(hid)

# Long Burst on an ability that strikes at once: its strength and what it leaves behind (x _hc_long); 1 for a timed
# move (that one runs longer on _ult_live instead) and for a wingmate's assist (the chip is the duty hero's)
func _ab_long(hid: String, assist: bool) -> float:
	return 1.0 if assist or _timed_move(hid) else _hc_long

# what an ability does (the hero on duty, or the wingmate's assist)
func _ability_effect(hid: String, assist: bool) -> void:
	var col: Color = Heroes.element_color(Heroes.element_of(hid))
	var ab: Dictionary = Heroes.ABILITIES.get(hid, Heroes.ABILITIES["rook"])
	var shout := String(ab.name).to_upper() + "!"
	if assist:
		shout = "%s: %s" % [String(Heroes.ROSTER[hid].name).to_upper(), shout]
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	_fx_add("nova", soldier_pos, 140.0 if not assist else 100.0, 0.6, 0.0, 3.2, col)
	_burst(soldier_pos, 46.0, col, 20)
	if _fx7_pic("flare") != null:   # Luna s cast flare bursts up from him (job 7), in his element
		_fx7_live.append({"kind": "flare", "born": time_alive, "col": col, "h": 150.0 if not assist else 110.0})
	if not assist:
		hitstop = maxf(hitstop, 0.1)
		shake = maxf(shake, 0.4)
	Sfx.play("ab_" + hid, 1.0 if not assist else 1.15)
	var base := _hero_unit()   # (not the weapon s own shot: with one weapon a hero a launcher s shell is five times a twin pistol s ball, and so were the abilities)
	var ups: int = _wing_ups if assist else _ult_ups   # ability upgrades bought (Heroes.ABILITY_UPS), in order
	# Long Burst (a hero chip) on an ability that strikes at once (its timed ones run longer on _ult_live): it hits
	# harder and what it leaves (freeze, burn, mark, stun, cloud, storm) lasts longer; his own cast only, not an assist
	var lb: float = _ab_long(hid, assist)
	base *= lb
	match hid:
		"sparks":
			# Overload: lightning jumps through the nearest bugs (8; 12 with upgrade 1; harder with 2; a stun with 3)
			var pool: Array = enemies.filter(func(e): return _can_hurt(e))
			pool.sort_custom(func(a, b): return a.pos.distance_squared_to(soldier_pos) < b.pos.distance_squared_to(soldier_pos))
			var from: Vector2 = _muzzle_world()
			for i in mini(pool.size(), 12 if ups >= 1 else 8):
				zaps.append({"a": from, "b": pool[i].pos, "life": 0.35, "seed": rng.randf() * 100.0})
				_ult_hit(pool[i], base * (9.0 if ups >= 2 else 7.0))
				if ups >= 3 and not _is_boss(pool[i]):
					pool[i].freeze_t = maxf(float(pool[i].get("freeze_t", 0.0)), 1.5 * lb)
				from = pool[i].pos
		"frost":
			# Whiteout: every bug freezes solid; a boss is slowed instead (longer with 1; harder with 2; mends the shield with 3)
			var hold: float = (4.5 if ups >= 1 else 3.0) * lb
			for e in enemies:
				if _is_boss(e):
					e.slow = 0.45
					e.slow_t = hold + 1.0
				else:
					e.freeze_t = hold
				_ult_hit(e, base * (4.0 if ups >= 2 else 2.0))
			if ups >= 3 and shield < shield_max:
				var add: float = minf(shield_max * 0.1, shield_max - shield)
				shield += add
				_float_text(Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY - 16.0), "SHIELD +%d" % roundi(add), Color(0.75, 0.92, 1.0))
			_fx_add("nova", Vector2(FIELD_W * 0.5, FIELD_H * 0.4), 300.0, 0.7, 0.0, 2.4, Color(0.75, 0.92, 1.0))
		"nyx":
			# Execute: the weak die, the rest are marked (marked bugs always crit). Upgrades: the
			# line rises to half health, the mark lasts longer, every bug put down gives a second back.
			var line: float = 0.5 if ups >= 1 else 0.4
			var downed := 0
			for e in enemies:
				if not _can_hurt(e):
					continue
				if not _is_boss(e) and e.type != "crate" and e.hp <= line * float(e.hp_max):
					_ult_kill(e)
					downed += 1
				else:
					_ult_hit(e, base * 4.0)
					e.mark_t = (10.0 if ups >= 2 else 6.0) * lb
			if ups >= 3 and downed > 0 and not assist:
				_ult_t = maxf(_ult_t - minf(float(downed), 10.0), 0.0)
		"ember":
			# Firestorm: everything burns (longer with 1; more burning ground with 2; a blast first with 3)
			var patches: int = 5 if ups >= 2 else 3
			for e in enemies:
				if String(StageData.ENEMIES[e.type].move) == "spore":
					_ult_kill(e)
					continue
				if ups >= 3:
					_ult_hit(e, base * 3.0)
				_ignite(e, (6.0 if ups >= 1 else 4.0) * lb, (0.01 if _is_boss(e) else 0.17) * float(e.hp_max))   # (2026-12-02, REVIEW-heroes-balance.md: was 0.03 on a boss, 0.14 on a bug: Ember killed bosses in half the median time and lost the stage 60 waves) (2026-12-03: until then the next stream bolt put it out on a boss at once)
			for i in patches:
				if _fire_patches.size() < 10:
					_fire_patches.append({"pos": Vector2(FIELD_W * (0.5 + (float(i) - (patches - 1) * 0.5) * (0.25 if patches == 3 else 0.18)), FIELD_H * 0.42), "life": 4.0, "max": 4.0, "r": 60.0, "ph": rng.randf() * TAU})
		"orbit", "gizmo", "tundra", "inkwell", "mirage", "blaze", "cinder", "tusk", "prism", "arc", "solstice", "berg":
			_hk_ability(hid, ups, base, assist)   # the second six and wave 1
		"hollow":
			# Phase Storm: bolts that pass through everything (5 s; 7 with 1; harder bolts with 2; nothing can hurt him with 3)
			_ult_live = 7.0 if ups >= 1 else 5.0
			_ult_kind = "phase"
			_live_ups = ups
		_:
			# Rook, Volley: two and a half times the fire rate (4 s; 6 with 1; harder bolts with 2; they pierce with 3)
			_ult_live = 6.0 if ups >= 1 else 4.0
			_ult_kind = "volley"
			_live_ups = ups

# the wingmate's small ring ORBITING THE HERO (CORE TAP merge 2026-12-04: the ability button it sat above is gone): his
# element, filling as his assist charges. The Wingmate is off (Heroes.WINGMATE); this keeps it working if switched on.
const WING_ORBIT_R := 46.0     # px from the hero's centre
const WING_ORBIT_SPEED := 0.9  # radians a second
func _draw_wing_chip() -> void:
	if _wing_id == "" or not _ability_open():
		return
	var a: float = time_alive * WING_ORBIT_SPEED
	var c: Vector2 = soldier_pos + Vector2(cos(a), sin(a) * 0.55) * WING_ORBIT_R   # a flat orbit, as seen from behind him
	var col: Color = Heroes.element_color(Heroes.element_of(_wing_id))
	Backdrop.dot(_hc, c, 12.0, Color(0.055, 0.09, 0.157, 0.82))
	_hc.draw_arc(c, 11.0, 0.0, TAU, 28, Color(1, 1, 1, 0.1), 1.5, true)
	_hc.draw_arc(c, 11.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - _wing_t / WING_CD), 28, Color(col, 0.85), 2.0, true)
	var icon: Texture2D = _tex_cached(UIKit.ELEMENT_ICON.get(Heroes.element_of(_wing_id), "el_energy"))
	if icon != null:
		_hc.draw_texture_rect(icon, Rect2(c - Vector2(7, 7), Vector2(14, 14)), false, Color(1, 1, 1, 0.9))

var _ult_icons := {}
func _tex_cached(icon_name: String) -> Texture2D:
	if not _ult_icons.has(icon_name):
		_ult_icons[icon_name] = UIKit.ic(icon_name)
	return _ult_icons[icon_name]

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_runner"): a lane lights up now and the ability is ready
func _dbg_runner() -> void:
	_lanes.append({"x": 330.0, "t": RUNNER_WARN * _warn_mult})
	_ult_t = 0.0

# capture hooks (tools/dev/capture.gd CAP_CALL): the end screens with some play behind them
func _dbg_win() -> void:
	_end_run(true)

func _dbg_lose() -> void:
	_end_run(false)

func _dbg_hero_down() -> void:   # the loss card when the hero fell (HERO DOWN, its line and its button)
	pilot_hp = 0.0
	_end_run(false)

# ------------------------------------------------------------------ KILL STREAK (2026-11-10)
# Kills in quick succession build a streak: every kill within STREAK_HOLD seconds of the last adds
# one, and each point is +1% coins from the bugs you kill (up to STREAK_MAX). Getting hit, or
# going quiet, ends it. It rewards staying on the attack, which is what playing by hand is for.
const STREAK_HOLD := 2.6
const STREAK_MAX := 50
var _streak := 0
var _streak_t := 0.0
var _streak_pop := 0.0
var _streak_best := 0

func _streak_add() -> void:
	_streak += 1
	_streak_t = STREAK_HOLD
	_streak_pop = 1.0
	_streak_best = maxi(_streak_best, _streak)
	if _streak == 10 or _streak == 25 or _streak == 50 or (_streak > 50 and _streak % 50 == 0):
		pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
		Sfx.play("streak", 1.0 + minf(_streak, 100) * 0.004)

func _streak_break() -> void:
	_streak = 0
	_streak_t = 0.0

func _streak_mult() -> float:
	return 1.0 + 0.01 * mini(_streak, STREAK_MAX)

func _update_streak(delta: float) -> void:
	_streak_pop = maxf(_streak_pop - delta * 5.0, 0.0)
	if _streak > 0:
		_streak_t -= delta
		if _streak_t <= 0.0:
			_streak_break()

# top right, under the HP bar: the count, a small "+n% coins", and a line that drains
# Overdrive (card): a thin meter under the hero that fills with kills, and runs down in gold while it is live
# ------------------------------------------------------------------ EVOLUTIONS THAT CHANGE THE SCREEN (2026-11-18)
# Three prototypes, agreed with Rudy: an evolution changes what happens on screen, not a number.
# THUNDER LANCE: a hit plants a lightning ROD in the bug (three at most); for ROD_T seconds it arcs to every
#   bug within ROD_R, until it runs out or the host dies.
# HUNTER SWARM: every 4th shot is a hunter: it homes, LATCHES on and drills, and jumps to the nearest bug
#   when its host dies (eight at most).
# CLUSTER STORM (new, from Shrapnel): the shards home in and bugs they kill burst again (in _kill).
const ROD_T := 2.2
const ROD_R := 118.0
const ROD_EVERY := 0.3
const LEECH_T := 4.5
const LEECH_EVERY := 0.25
const LEECH_JUMP := 280.0
var _hunters := false
var _cluster := false
var _leeches: Array = []          # {"eid", "life", "k", "ph"}
var _rod_cd := 0.0

# Second round (the same night):
# RAILSHOT: every BEAM_CD seconds he HOLDS a beam for BEAM_T: a column straight up from the muzzle that
#   follows him and burns every bug in it (the old "every 4th shot is a rail" is gone).
# FLAK WALL: every WALL_CD seconds a wall of flak hangs across the field above him for WALL_T: bugs that
#   cross it are hurt and slowed. It never touches the hero.
# AFTERBURNER (new, from Overdrive): while Overdrive runs he leaves a burning wake; bugs that cross it
#   catch fire. Overdrive lasts 1.5 s longer.
const BEAM_CD := 5.0
const BEAM_T := 1.3
const BEAM_W := 17.0
const WALL_CD := 8.0
const WALL_T := 3.5
const WALL_HALF := 120.0
const WALL_UP := 170.0
const WAKE_T := 2.5
const WAKE_R := 30.0
var _beam_cd := 2.0
var _beam_t := 0.0
var _beam_k := 0.0
var _flak := false
var _wall_cd := 3.0
var _wall_t := 0.0
var _wall_k := 0.0
var _wall_at := Vector2.ZERO
var _wake := false
var _prism := false               # Prism Shot: the first bounce of a shot splits to three bugs
var _wake_pts: Array = []         # {"pos", "life"}
var _wake_k := 0.0

# WHO DID THE DAMAGE (2026-11-25, the evolution balance pass, REVIEW-evolutions.md). Every evolution has
# its own row in the damage list of the end screen (_dmg_by, keyed by its card id): a shot an evolution
# FIRES carries that id as "evo" (the fan, a wingman s shot, a homing shard, a split), what it does by
# itself goes through _hevo_hurt, and the fire of the wake / the fire ring is marked on the bug ("burn_by").
# _dmg_lift is read by the test player only (tools/balance_sim.gd): what an evolution s PLAIN NUMBERS
# (a signature s damage, Storm Volley s faster trigger, Flak Wall s side shots, Thunder Lance s pierce,
# Guardian Wing s stronger drone, Afterburner s longer Overdrive, the crits of the dark ring) added to
# hits that stay in the hero s or the drone s own row.
const STORM_BURST := 1            # Storm Volley: the shots it adds to a burst (was 2)...
const STORM_RATE := 1.0           # ...and its fire rate (was 1.15, a bonus the card never mentioned)
const FLAK_SIDES := 2             # Flak Wall: the side shots it adds...
const FLAK_EVERY := 4             # ...every Nth volley (the rhythm of a Split Shot card at level 1, where they have always been)
const WM_DRONE := 1.6             # Guardian Wing: the drone s damage
const WM_SHOT := 0.96             # a wingman s shot, as a share of one of the hero s (the drone s bonuses are applied once, on the hit; it was 0.6 with those bonuses applied twice)
const WM_MEND := 0.005            # the share of the shield it mends a second (was 0.01)
# AGAINST A BOSS (Rudy 2026-11-26: "can we make it so each does something against a boss"). Six evolutions
# lived off a crowd (bounces, bursts on a kill, arcs to neighbours) and did nothing to a boss alone, which
# since the long boss fights is a big part of a stage. Each now has a boss half; the dials, in hero shots:
const BOSS_BEAM := 1.8            # Railshot: the beam bores into a boss this much harder
const BOSS_ROD := 3.0             # Thunder Lance: a rod in a boss discharges INTO it, this x its arc, every ROD_EVERY
const BOSS_WING := 1.5            # Guardian Wing: the wingmen s shots at a boss
const BOSS_CLUSTER_EVERY := 6     # Cluster Storm: every Nth hero hit on a boss chips a burst out of it:
const BOSS_CLUSTER := 1.5         #   this much to the boss, and four shards fly off after its brood
const BOSS_PRISM := 0.5           # Prism Shot: with nothing to bounce to, the shot splits INSIDE the boss (this x the bounce)
const BOSS_HUNTER := 1.0          # Hunter Swarm already drills a boss well (REVIEW-evolutions.md): left as it is
var _boss_hits := 0
const CLUSTER_DMG := 0.85         # Cluster Storm: a homing shard s hit, as a share of a plain shard s (they nearly always land; was 1.0; 0.7 broke the chain of bursts at stage 30)
const WAKE_OD := 1.5              # Afterburner: the seconds it adds to an Overdrive (the number itself is in _kill)
const SPLIT_CARD_N := [0, 1, 1, 2, 2, 2]   # the side shots the Split Shot card gives by its level (as in _pick_card)
# BY WEAPON (2026-11-25, REVIEW-evolutions-weapons.md). The numbers above were set with the pistol in hand.
# An evolution s own effect is measured in "one of the hero s shots", and one shot is a very different
# thing on each weapon (a twin ball is small, a launcher shell is huge), so the same evolution was a dead
# pick on one weapon and the best pick on another. Each evolution has a factor per weapon (keyed by its
# shot shape: pellet = pistol, ball = twin pistols, stream = rifle, boulder = launcher; left out = 1) on what it
# does ITSELF: the beam, the fan, Flak Wall s own two side shots, a hunter s drilling, a wingman s shot,
# a homing shard, a split bounce. The weapons themselves are not touched.
const EVO_CLASS := {
	"railstorm":     {"ball": 2.6, "stream": 1.8},
	"storm_volley":  {"ball": 1.5},
	"flak_wall":     {"pellet": 0.65, "ball": 4.5, "boulder": 2.0},   # (the pistol too: a later Split Shot pick used to wipe its two side shots in about half the fights; kept every time they did 20% of all damage)
	"gem_barrage":   {"boulder": 0.6},
	"guardian_wing": {"ball": 1.6, "stream": 1.3, "boulder": 0.75},
	"cluster_storm": {"ball": 1.8, "stream": 1.4, "boulder": 0.6},
	"prism_shot":    {"boulder": 0.75},
}
const STORM_SHELL := 0.5          # Storm Volley on the launcher: the small shell it adds hits at this share of a Burst Fire shell (it was a quarter of all his damage)
const STORM_TWIN_RATE := 1.1      # Storm Volley on the twin pistols: one ball more among three is little and it slows the trigger, so they also fire this much faster
var _storm_rate := 1.0            # Storm Volley s fire rate in this fight

func _evo_k(id: String) -> float:
	return float(EVO_CLASS.get(id, {}).get(_shot_shape, 1.0))
var _dmg_lift := {}
var _sig_id := ""                 # the signature taken: its card id = the key of its damage row
var _sig_fed := 0.0               # health the void ring gave back (for the test player)

func _lift(k: String, v: float) -> void:
	_dmg_lift[k] = float(_dmg_lift.get(k, 0.0)) + v

# One of our shots has hit (the bullet loop calls this in place of the plain count): whose row it goes under.
func _hevo_count(b: Dictionary, dmg: float, e: Dictionary) -> void:
	if b.has("evo"):
		_count_dmg(String(b.evo), dmg, e)
	elif b.get("drone", false):
		if _wingmen:
			_lift("guardian_wing", minf(dmg, maxf(float(e.hp), 0.0)) * (1.0 - 1.0 / WM_DRONE))
		_count_dmg("drone", dmg, e)
	else:
		var lane: int = int(b.get("lane", 0))
		var own: float = _hevo_own(dmg, e, lane < 70)
		if _flak and lane >= 20 and lane < 30:   # a side shot: the share of them Flak Wall added
			if lane - 20 >= _split_n - FLAK_SIDES:   # its own two are the last two thrown
				_lift("flak_wall", own)
		if _thunder and lane < 60 and int(b.get("pierce_left", 0)) == 0 and not b.get("pierce", false) and b.has("hits") and not b.hits.is_empty():   # the last bug a shot can pass to: the pierce Thunder Lance brought
			_lift("thunder_lance", own)
		if float(e.get("mark_by_t", 0.0)) > time_alive and b.get("lucky", false):   # the dark ring marked it: this crit is (nearly always) the ring s
			_lift(_sig_id, own * (1.0 - 1.0 / maxf(_crit_dmg, 1.0)) * (1.0 - clampf(_crit_rate, 0.0, 1.0)))

# A hit of the hero s own (a shot, its blast, its chain spark): his row. Returns what is left of it once
# the evolutions plain numbers have had their share (`shots`: it came off the trigger, so more shots = more of it).
func _hevo_own(dmg: float, e: Dictionary, shots: bool = true) -> float:
	var got: float = minf(dmg, maxf(float(e.hp), 0.0))
	_count_dmg("hero", dmg, e)
	if SIGP_OLD and _sig_id != "":   # (the sim's SIM_SIG_OLD=1: the old flat +25% damage, under the signature's row)
		_lift(_sig_id, got * (1.0 - 1.0 / 1.25))
		got /= 1.25
	if _sigp_vol_t > 0.0 and shots:   # SIGNATURE POWERS: the free Volley of Rook's Crossfire fired this share of his shots
		_lift(_sig_id, got * SIGP_ROOK_SHARE)
		got *= 1.0 - SIGP_ROOK_SHARE
	if _storm and shots:
		var f: float = _storm_share()
		_lift("storm_volley", got * f)
		got *= 1.0 - f
	if _wake and shots and _od_t > 0.0:   # Afterburner: the seconds it adds to an Overdrive (half of a doubled shot, for that share of its time)
		_lift("afterburner", got * 0.5 * WAKE_OD / (_od_len + WAKE_OD))
	return got

# Storm Volley s extra burst shot and its fire rate: the share of his shots that are its doing (the same
# sums as _aim_and_fire and _fire: the pistol and the rifle fire more often, the twins throw more balls
# at once, the launcher adds small shells).
func _storm_share() -> float:
	var n: float = float(burst_count)
	var m: float = maxf(n - float(STORM_BURST), 1.0)
	var a := 1.0
	var z := 1.0
	match _shot_shape:
		"boulder":
			var s: float = 0.45 if _burst_pen > 0.3 else 0.6
			z = 1.0 + s * (m - 1.0)
			a = z + s * STORM_SHELL * (n - m)
		"ball":
			var p: float = float(int(_weapon().projectiles) + extra_projectiles)
			a = (p + n - 1.0) / (1.0 + _burst_pen * (n - 1.0))
			z = (p + m - 1.0) / (1.0 + _burst_pen * (m - 1.0))
		_:
			a = n / (1.0 + _burst_pen * (n - 1.0))
			z = m / (1.0 + _burst_pen * (m - 1.0))
	return clampf(1.0 - z / maxf(a * _storm_rate, 0.001), 0.0, 0.95)

func _hero_evo_reset() -> void:
	_hunters = false
	_cluster = false
	_leeches = []
	_rod_cd = 0.0
	_beam_cd = 2.0
	_beam_t = 0.0
	_flak = false
	_wall_cd = 3.0
	_wall_t = 0.0
	_wake = false
	_prism = false
	_wake_pts = []
	_dmg_lift = {}
	_sig_id = ""
	_sig_fed = 0.0
	_sigp_reset()   # SIGNATURE POWERS

func _hevo_hurt(e: Dictionary, d: float, src: String = "hero") -> void:
	_count_dmg(src, d, e)
	e.hp -= d
	e.hit_t = HIT_FLINCH_T * 0.5
	stat_pilot_dmg += d

func _hevo_tick2(delta: float) -> void:
	var busy: bool = not enemies.is_empty() and pilot_hp > 0.0
	if _railstorm:
		if _beam_t > 0.0:
			_beam_t -= delta
			_beam_k += delta
			if _beam_k >= 0.1:
				_beam_k = 0.0
				var bx: float = _muzzle_at(0).x
				for e in enemies:
					if float(e.hp) > 0.0 and _can_hurt(e) and float(e.pos.y) < soldier_pos.y and absf(float(e.pos.x) - bx) < BEAM_W + float(e.r):
						_hevo_hurt(e, _hevo_shot() * 0.8 * _evo_k("railstorm") * (BOSS_BEAM if _is_boss(e) else 1.0), "railstorm")
		elif busy:
			_beam_cd -= delta
			if _beam_cd <= 0.0:
				_beam_cd = BEAM_CD
				_beam_t = BEAM_T
				Sfx.play("shot_charge", 0.7)
				shake = maxf(shake, 0.2)
				if _rig_view:
					_rig_view.fire(1.6)
	if _flak:
		if _wall_t > 0.0:
			_wall_t -= delta
			_wall_k += delta
			if _wall_k >= 0.2:
				_wall_k = 0.0
				for e in enemies:
					if float(e.hp) > 0.0 and _can_hurt(e) and absf(float(e.pos.y) - _wall_at.y) < float(e.r) + 10.0 and absf(float(e.pos.x) - _wall_at.x) < WALL_HALF + float(e.r):
						_hevo_hurt(e, _hevo_shot() * 0.6, "flak_wall")
						if not _is_boss(e):
							e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.5)
							e.slow = maxf(float(e.get("slow", 0.0)), 0.5)
						_fx_add("impact", Vector2(e.pos.x, _wall_at.y), 16.0, 0.14, rng.randf() * TAU, 1.4, Color(1.0, 0.75, 0.35))
		elif busy:
			_wall_cd -= delta
			if _wall_cd <= 0.0:
				_wall_cd = WALL_CD
				_wall_t = WALL_T
				_wall_at = Vector2(clampf(soldier_pos.x, WALL_HALF + 6.0, FIELD_W - WALL_HALF - 6.0), maxf(soldier_pos.y - WALL_UP, HUD_H + 90.0))
				Sfx.play("shot_heavy", 1.3)
	if _wake:
		if _od_t > 0.0 and (_wake_pts.is_empty() or Vector2(_wake_pts[-1].pos).distance_to(soldier_pos) > 14.0) and _wake_pts.size() < 40:
			_wake_pts.append({"pos": soldier_pos + Vector2(0.0, 6.0), "life": WAKE_T})
		_wake_k += delta
		var bite: bool = _wake_k >= 0.2
		if bite:
			_wake_k = 0.0
		var keep: Array = []
		for p in _wake_pts:
			p.life = float(p.life) - delta
			if float(p.life) <= 0.0:
				continue
			keep.append(p)
			if not bite:
				continue
			for e in enemies:
				if float(e.hp) > 0.0 and e.type != "spore" and _can_hurt(e) and Vector2(e.pos).distance_to(p.pos) < WAKE_R + float(e.r):
					var wd: float = (0.006 if _is_boss(e) else 0.05) * float(e.hp_max)
					if float(e.get("burn_t", 0.0)) <= 0.0 or float(e.get("burn_dps", 0.0)) <= wd:   # this fire is the wake s (for the damage list)
						e["burn_by"] = "afterburner"
						e["burn_by_t"] = time_alive + 2.0
					_ignite(e, 2.0, wd)
		_wake_pts = keep

# a painted strip (Luna pack 1) repeated along -y from the current origin for `length` px, `width` wide,
# sliding along itself by `scroll` px; the strip s top and bottom meet without a seam (tools/cut_fx1.gd)
# `ends` > 0: the two ends fade out over that many px (the strip is then laid in short slices)
func _p1_strip(tex: Texture2D, length: float, width: float, scroll: float, col: Color, ends: float = 0.0) -> void:
	var th: float = width * tex.get_height() / tex.get_width()
	if th < 2.0 or length <= 0.0:
		return
	var ph: float = fposmod(scroll, th)   # where in the strip the first piece starts
	var d := 0.0
	for _i in 96:   # never more pieces than this, whatever the numbers
		if d >= length:
			break
		var seg: float = maxf(minf(th - ph, length - d), 0.5)
		var c2 := col
		if ends > 0.0:
			seg = minf(seg, 8.0)
			c2.a *= clampf(minf(d + seg * 0.5, length - d - seg * 0.5) / ends, 0.0, 1.0)
		draw_texture_rect_region(tex, Rect2(-width * 0.5, -(d + seg), width, seg), Rect2(0.0, tex.get_height() * (1.0 - minf((ph + seg) / th, 1.0)), tex.get_width(), tex.get_height() * seg / th), c2)
		d += seg
		ph = fposmod(ph + seg, th) if ph + seg < th - 0.01 else 0.0

func _hevo_draw2() -> void:
	if _beam_t > 0.0:
		var m: Vector2 = _muzzle_at(0)
		var k: float = clampf(_beam_t / BEAM_T, 0.0, 1.0)
		var w: float = BEAM_W * (0.55 + 0.45 * sin(k * PI)) * (1.0 + 0.12 * sin(time_alive * 40.0))
		var el: Color = Heroes.element_color(Heroes.element_of(_hero_id))
		if _p1.has("beam"):   # Luna s white beam strip, coloured for the hero, running up the screen; her flare at the gun
			draw_set_transform(m, 0.0, Vector2.ONE)
			_p1_strip(_p1["beam"], m.y + 20.0, w * 6.5, time_alive * 900.0, Color(el.lerp(Color.WHITE, 0.25), 0.95))
			_p1_strip(_p1["beam"], m.y + 20.0, w * 3.2, time_alive * 1300.0, Color(1, 1, 1, 0.9))
			if _p1.has("beam_flare"):
				var fw: float = w * 7.0
				draw_texture_rect(_p1["beam_flare"], Rect2(-fw * 0.5, -fw * 0.5, fw, fw), false, el.lerp(Color.WHITE, 0.5))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_rect(Rect2(m.x - w * 1.6, 0.0, w * 3.2, m.y), Color(el, 0.16))
			draw_rect(Rect2(m.x - w, 0.0, w * 2.0, m.y), Color(el, 0.45))
			draw_rect(Rect2(m.x - w * 0.35, 0.0, w * 0.7, m.y), Color(1, 1, 1, 0.9))
			Backdrop.dot(self, m, w * 1.5, Color(1, 1, 1, 0.7))
	elif _railstorm and _beam_cd < 0.6 and not enemies.is_empty():   # the half second before: a thin line shows where it will go
		var m2: Vector2 = _muzzle_at(0)
		draw_line(m2, Vector2(m2.x, 0.0), Color(1, 1, 1, 0.25), 1.0)
	if _wall_t > 0.0:
		var a: float = clampf(_wall_t / 0.4, 0.0, 1.0) * clampf((WALL_T - _wall_t) / 0.2, 0.0, 1.0)
		var col := Color(1.0, 0.72, 0.3)
		if _p1.has("flak_wall"):   # Luna s wall of flak bursts, laid on its side and drifting along itself
			draw_set_transform(_wall_at + Vector2(-WALL_HALF - 20.0, 0.0), PI * 0.5, Vector2.ONE)
			_p1_strip(_p1["flak_wall"], WALL_HALF * 2.0 + 40.0, 96.0, time_alive * 30.0, Color(1, 1, 1, a), 44.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			a = 0.0   # the code wall below draws nothing
		draw_rect(Rect2(_wall_at.x - WALL_HALF, _wall_at.y - 9.0, WALL_HALF * 2.0, 18.0), Color(col, 0.2 * a))
		draw_line(_wall_at - Vector2(WALL_HALF, 0.0), _wall_at + Vector2(WALL_HALF, 0.0), Color(col, 0.95 * a), 3.0, true)
		for i in 13:   # flak puffs popping along it
			var u: float = fposmod(i * 0.618 + time_alive * (0.9 + 0.13 * (i % 4)), 1.0)
			var px: float = _wall_at.x - WALL_HALF + (i + 0.5) * (WALL_HALF * 2.0 / 13.0)
			Backdrop.dot(self, Vector2(px, _wall_at.y + sin(i * 2.4) * 5.0), 3.0 + 9.0 * u, Color(col, (1.0 - u) * 0.8 * a))
	if _p1.has("fire_trail") and _wake_pts.size() > 1:   # Luna s line of fire, laid as one ribbon along the wake
		var run := 0.0
		for i in range(1, _wake_pts.size()):
			var pa: Vector2 = _wake_pts[i - 1].pos
			var pb: Vector2 = _wake_pts[i].pos
			var dl: float = pa.distance_to(pb)
			if dl < 0.5 or dl > 120.0:
				continue
			var lk2: float = clampf(float(_wake_pts[i].life) / WAKE_T, 0.0, 1.0)
			draw_set_transform(pa, (pb - pa).angle() + PI * 0.5, Vector2.ONE)
			_p1_strip(_p1["fire_trail"], dl + 1.0, WAKE_R * 3.6 * (0.6 + 0.4 * lk2), run - time_alive * 40.0, Color(1, 1, 1, 0.9 * minf(lk2 * 2.0, 1.0)))
			run += dl
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	for p in _wake_pts:
		var lk: float = clampf(float(p.life) / WAKE_T, 0.0, 1.0)
		var fl: float = 0.85 + 0.15 * sin(time_alive * 22.0 + float(p.pos.x))
		Backdrop.dot(self, Vector2(p.pos), WAKE_R * (0.5 + 0.5 * lk) * fl, Color(1.0, 0.45, 0.12, 0.22 * lk))
		Backdrop.dot(self, Vector2(p.pos), WAKE_R * 0.4 * lk * fl, Color(1.0, 0.8, 0.35, 0.5 * lk))

func _hevo_shot() -> float:   # one of the hero s shots, the measure for what these do
	return float(_weapon().damage) * damage_mult

func _hevo_hit(b: Dictionary, e: Dictionary) -> void:
	if b.get("drone", false) or b.has("src"):
		return
	if _thunder and _rod_cd <= 0.0 and float(e.get("rod_t", 0.0)) <= 0.0 and float(e.hp) > 0.0 and not b.get("shrap", false):
		var rods := 0
		for o in enemies:
			if float(o.get("rod_t", 0.0)) > 0.0:
				rods += 1
		if rods < 3:
			e["rod_t"] = ROD_T
			e["rod_k"] = 0.0
			_rod_cd = 0.7
			_fx_add("nova", Vector2(e.pos), 30.0, 0.22, 0.0, 1.6, Color(1.0, 0.85, 0.4))
			Sfx.play("spit", 1.8)
	if _cluster and _is_boss(e) and float(e.hp) > 0.0 and not b.get("shrap", false):   # Cluster Storm against a boss
		_boss_hits += 1
		if _boss_hits >= BOSS_CLUSTER_EVERY:
			_boss_hits = 0
			_hevo_hurt(e, _hevo_shot() * BOSS_CLUSTER * _evo_k("cluster_storm"), "cluster_storm")
			_fx_add("nova", Vector2(b.pos), 40.0, 0.25, 0.0, 1.5, Color(1.0, 0.8, 0.35, 0.8))
			var c_turn: float = rng.randf() * TAU
			for ci in 4:
				if _shard_q.size() >= 40:
					break
				_shard_q.append({"pos": Vector2(b.pos), "vel": Vector2.RIGHT.rotated(c_turn + TAU * ci / 4.0) * 440.0, "dmg": _hevo_shot() * maxf(_shrap_dmg, 0.35) * CLUSTER_DMG * _evo_k("cluster_storm"), "r": 9.0, "tid": -2, "col": "gold",
					"big": false, "pierce": false, "hits": [e.id], "spark": 0, "pierce_left": 0, "frost": false, "rail": false, "lucky": false, "shape": "pellet", "sn": ci,
					"born": time_alive, "lane": 70 + ci, "ttl": 0.75, "weld": 0, "shrap": true, "seek": 7.0, "evo": "cluster_storm"})
	if b.get("hunter", false) and float(e.hp) > 0.0 and _leeches.size() < 8:
		_leeches.append({"eid": int(e.id), "life": LEECH_T, "k": 0.0, "ph": rng.randf() * TAU})

func _hevo_tick(delta: float) -> void:
	_rod_cd = maxf(_rod_cd - delta, 0.0)
	if _thunder:
		for e in enemies:
			if float(e.get("rod_t", 0.0)) <= 0.0:
				continue
			e.rod_t = float(e.rod_t) - delta
			e.rod_k = float(e.rod_k) + delta
			if float(e.rod_k) < ROD_EVERY:
				continue
			e.rod_k = 0.0
			var d: float = _hevo_shot() * 0.3
			if _is_boss(e) and float(e.hp) > 0.0 and _can_hurt(e):   # a rod in a boss grounds itself in the boss
				_hevo_hurt(e, d * BOSS_ROD, "thunder_lance")
				zaps.append({"a": Vector2(e.pos) + Vector2(0.0, -float(e.r) - 12.0), "b": Vector2(e.pos) + Vector2(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.2, 0.5)) * float(e.r), "life": 0.16, "seed": rng.randf() * 100.0})
			for o in enemies:
				if o.id != e.id and float(o.hp) > 0.0 and _can_hurt(o) and Vector2(o.pos).distance_to(e.pos) < ROD_R:
					_count_dmg("thunder_lance", d, o)
					o.hp -= d
					o.hit_t = HIT_FLINCH_T
					stat_pilot_dmg += d
					zaps.append({"a": Vector2(e.pos) + Vector2(0.0, -float(e.r) - 12.0), "b": Vector2(o.pos), "life": 0.16, "seed": rng.randf() * 100.0})
	if _leeches.is_empty():
		return
	var by_id := {}
	for e in enemies:
		if float(e.hp) > 0.0:
			by_id[int(e.id)] = e
	var keep: Array = []
	for l in _leeches:
		l.life = float(l.life) - delta
		if float(l.life) <= 0.0:
			continue
		if not by_id.has(int(l.eid)):   # the host is gone: jump to the nearest bug
			var from: Vector2 = l.get("at", soldier_pos)
			var best = null
			var bd := LEECH_JUMP
			for o in enemies:
				if float(o.hp) > 0.0 and _can_hurt(o) and Vector2(o.pos).distance_to(from) < bd:
					bd = Vector2(o.pos).distance_to(from)
					best = o
			if best == null:
				continue
			l.eid = int(best.id)
			zaps.append({"a": from, "b": Vector2(best.pos), "life": 0.18, "seed": rng.randf() * 100.0})
			by_id[int(best.id)] = best
		var h: Dictionary = by_id[int(l.eid)]
		l["at"] = Vector2(h.pos)
		l["hr"] = float(h.r)
		l.k = float(l.k) + delta
		if float(l.k) >= LEECH_EVERY:
			l.k = 0.0
			var ld: float = _hevo_shot() * 0.3 * _evo_k("gem_barrage")
			if _can_hurt(h):
				_count_dmg("gem_barrage", ld, h)
				h.hp -= ld
				h.hit_t = HIT_FLINCH_T * 0.5
				stat_pilot_dmg += ld
		keep.append(l)
	_leeches = keep


# Third round: STORM VOLLEY sweeps a fan of bolts across the sky every FAN_CD seconds (left to right, then
# right to left); GUARDIAN WING puts two small wingmen beside the hero (Luna s scout drone, small) that
# shoot the nearest bug.
const FAN_CD := 6.0
const FAN_N := 11
const WM_OFF := 40.0
const WM_W := 24.0
var _storm := false
var _fan_cd := 3.0
var _fan_left := 0
var _fan_k := 0.0
var _fan_dir := 1.0
var _wingmen := false
var _wm_p := [Vector2.ZERO, Vector2.ZERO]
var _wm_t := [0.0, 0.35]
var _wm_flash := [0.0, 0.0]

func _hevo3_reset() -> void:
	_storm = false
	_storm_rate = 1.0
	_fan_cd = 3.0
	_fan_left = 0
	_wingmen = false
	_wm_p = [Vector2.ZERO, Vector2.ZERO]

func _hevo_tick3(delta: float) -> void:
	var busy: bool = not enemies.is_empty() and pilot_hp > 0.0
	if _storm:
		if _fan_left > 0:
			_fan_k -= delta
			while _fan_k <= 0.0 and _fan_left > 0:
				_fan_k += 0.05
				var u: float = 1.0 - float(_fan_left - 1) / float(FAN_N - 1)   # 0 .. 1 across the sweep
				var ang: float = -PI / 2.0 + _fan_dir * deg_to_rad(lerpf(-58.0, 58.0, u))
				_shard_q.append({"pos": _muzzle_world(), "vel": Vector2.RIGHT.rotated(ang) * 700.0, "dmg": _hevo_shot() * 0.9 * _evo_k("storm_volley"), "r": 10.0, "tid": -2, "col": "cyan",
					"big": true, "pierce": false, "hits": [], "spark": 0, "pierce_left": 1, "frost": false, "rail": false, "lucky": false, "shape": "pellet", "sn": 0,
					"born": time_alive, "lane": 81, "ttl": 1.3, "weld": 0, "evo": "storm_volley"})
				_bond_flavour(_shard_q[-1])
				_fan_left -= 1
		elif busy:
			_fan_cd -= delta
			if _fan_cd <= 0.0:
				_fan_cd = FAN_CD
				_fan_left = FAN_N
				_fan_k = 0.0
				_fan_dir = -_fan_dir
				Sfx.play("shot_charge", 1.25)
	if _wingmen:
		for i in 2:
			var want: Vector2 = soldier_pos + Vector2(WM_OFF * (-1.0 if i == 0 else 1.0), 14.0 + 4.0 * sin(time_alive * 2.3 + i * 2.0))
			_wm_p[i] = want if _wm_p[i] == Vector2.ZERO else Vector2(_wm_p[i]).lerp(want, minf(delta * 7.0, 1.0))
			_wm_flash[i] = maxf(float(_wm_flash[i]) - delta, 0.0)
			_wm_t[i] = float(_wm_t[i]) - delta
			if float(_wm_t[i]) > 0.0 or not busy:
				continue
			var best = null
			var bd := 340.0
			for o in enemies:
				if float(o.hp) > 0.0 and _can_hurt(o) and o.type != "crate" and Vector2(o.pos).distance_to(_wm_p[i]) < bd:
					bd = Vector2(o.pos).distance_to(_wm_p[i])
					best = o
			if best == null:
				continue
			_wm_t[i] = 0.7
			_wm_flash[i] = 0.1
			_bc_shot(Vector2(_wm_p[i]) + Vector2(0.0, -10.0), best, _hevo_shot() * WM_SHOT * _evo_k("guardian_wing") * (BOSS_WING if _is_boss(best) else 1.0), true, false)
			_shard_q[-1]["evo"] = "guardian_wing"

func _hevo_draw3() -> void:
	if not _wingmen or not _tex.has("body_scout"):
		return
	var tx: Texture2D = _tex["body_scout"]
	var h: float = WM_W * tx.get_height() / tx.get_width()
	for i in 2:
		if _wm_p[i] == Vector2.ZERO:
			continue
		Backdrop.soft_glow(self, Vector2(_wm_p[i]), WM_W * 0.95, Color(1.0, 0.82, 0.4, 0.3 + 0.06 * sin(time_alive * 3.0 + i * 2.0)))   # a soft gold light under it, as under the base s guard drone (a flat disc and a ring stood here and washed the drone out)
		draw_texture_rect(tx, Rect2(Vector2(_wm_p[i]) - Vector2(WM_W, h) * 0.5, Vector2(WM_W, h)), false, Color(1.6, 1.5, 1.3))
		if float(_wm_flash[i]) > 0.0:
			Backdrop.dot(self, Vector2(_wm_p[i]) + Vector2(0.0, -h * 0.5), 5.0, Color(1, 1, 1, 0.8))


# HERO SIGNATURES = AN AURA (agreed with Rudy): his signature evolution puts a ring of his element round
# him (SIG_R); bugs inside it feel that element twice a second: ice slows, fire burns, electric zaps
# the nearest, energy hurts everything in it, void feeds him, dark marks them (every hit a crit).
const SIG_R := 96.0
var _sig_aura := ""
var _sig_k := 0.0

func _hevo_tick4(delta: float) -> void:
	_sigp_tick(delta)   # SIGNATURE POWERS
	if _sig_aura == "" or pilot_hp <= 0.0:
		return
	_sig_k += delta
	if _sig_k < 0.5:
		return
	_sig_k = 0.0
	var near = null
	var nd := SIG_R + 60.0
	for e in enemies:
		if float(e.hp) <= 0.0 or not _can_hurt(e) or e.type == "crate":
			continue
		var d: float = Vector2(e.pos).distance_to(soldier_pos) - float(e.r)
		if d > SIG_R:
			continue
		if d < nd:
			nd = d
			near = e
		if _hk != "":   # the second six: his own ring
			_hk_sig(e)
			continue
		match _sig_aura:
			"frost":
				if not _is_boss(e):
					e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.7)
					e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
			"solar":
				if e.type != "spore":
					var sd: float = (0.005 if _is_boss(e) else 0.04) * float(e.hp_max)
					if float(e.get("burn_t", 0.0)) <= 0.0 or float(e.get("burn_dps", 0.0)) <= sd:   # this fire is the ring s (for the damage list)
						e["burn_by"] = _sig_id
						e["burn_by_t"] = time_alive + 1.5
					_ignite(e, 1.5, sd)
			"ion":
				_hevo_hurt(e, _hero_unit() * 0.35, _sig_id)
			"void":
				_hevo_hurt(e, _hero_unit() * 0.15, _sig_id)
				_sig_fed += minf(pilot_hp_max * 0.004, pilot_hp_max - pilot_hp)
				pilot_hp = minf(pilot_hp + pilot_hp_max * 0.004, pilot_hp_max)
			"nightmare":
				if float(e.get("mark_t", 0.0)) < 1.0:   # this mark is the ring s (for the test player s count)
					e["mark_by_t"] = time_alive + 1.0
				e.mark_t = maxf(float(e.get("mark_t", 0.0)), 1.0)
	if _hk != "":
		_hk_sig_end(near)
	if _sig_aura == "scavenger" and near != null:
		_hevo_hurt(near, _hero_unit() * 1.2, _sig_id)
		zaps.append({"a": soldier_pos, "b": Vector2(near.pos), "life": 0.16, "seed": rng.randf() * 100.0})

func _hevo_draw4() -> void:
	_sigp_draw()   # SIGNATURE POWERS
	if _sig_aura == "" or pilot_hp <= 0.0:
		return
	var col: Color = Shots.colours(_shot_key)[1] if _hk != "" else Heroes.element_color(_sig_aura)
	var br: float = 0.5 + 0.5 * sin(time_alive * 2.6)
	if _p2.has("aura_ring"):   # Luna s white ring of power (the ring is 0.82 of her picture), coloured for the hero, turning slowly, breathing
		var aw: float = SIG_R * 2.0 / 0.82 * (1.0 + 0.02 * br)
		draw_set_transform(soldier_pos, time_alive * 0.35, Vector2.ONE)
		draw_texture_rect(_p2["aura_ring"], Rect2(-aw * 0.5, -aw * 0.5, aw, aw), false, Color(col.lerp(Color.WHITE, 0.2), 0.6 + 0.25 * br))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	Backdrop.dot(self, soldier_pos, SIG_R, Color(col, 0.05 + 0.03 * br))
	draw_arc(soldier_pos, SIG_R, 0.0, TAU, 64, Color(col, 0.35 + 0.2 * br), 1.5, true)
	for i in 6:   # six short arcs turning on the ring
		var a0: float = time_alive * 0.7 + TAU * i / 6.0
		draw_arc(soldier_pos, SIG_R - 5.0, a0, a0 + 0.32, 8, Color(col, 0.75), 2.5, true)

# ==== SIGNATURE POWERS (LONGEVITY-MAP.md item 4a, 2026-12-04) ====
# Every signature evolution used to add the same flat +25% damage and -15% damage taken. Now each brings a power of
# HIS OWN instead, built from his ability, passive and weapon (REVIEW-fz-rotation.md: the table and the measured
# shares). His ring and his card's old top trick stay as they were. Every bit of damage a power adds goes under the
# signature's own row (_lift / _hevo_hurt / a bullet's "evo" with _sig_id), so tools/balance_sim.gd can weigh one
# against another ("damage share ... since taken"). No new text on the fight screen; only effects the game already
# draws (zaps, sparks, rings, nova, impact, the roar, the phantom). Numbers: first tune 2026-12-04 (the big pass later).
static var SIGP_OLD := false     # tools/balance_sim.gd SIM_SIG_OLD=1: the old flat signature (+25% damage, -15% taken, lifted under its row), to compare
const SIGP_ROOK_EVERY := 5.0      # ROOK, Crossfire: a free Volley this often (seconds) ...
const SIGP_ROOK_T := 2.0          # ... running this long, at Volley's own 2.5x fire rate
const SIGP_ROOK_SHARE := 0.6      # ... = this share of his shots in it are the extra ones (1 - Volley's 0.4 interval)
const SIGP_SPARKS_EVERY := 2.0    # SPARKS, Storm Coil: a small Overload this often ...
const SIGP_SPARKS_N := 6          # ... leaping through this many of the nearest enemies ...
const SIGP_SPARKS_DMG := 12.0     # ... each hit for this many hero shots (HERO_UNIT)
const SIGP_FROST_BRITTLE := 0.35  # FROST, Absolute Zero: slowed or frozen enemies take this much more from his hits
const SIGP_HOLLOW_ECHO := 0.35    # HOLLOW, Event Horizon: every shell that bursts bursts again a moment later, as wide,
                                  # hitting everything in it for this share of the shell's own hit (his Rift Specialty already drags enemies in)
const SIGP_HOLLOW_ECHO_T := 0.35  # ... this long after the first burst
const SIGP_NYX_LINE := 0.3        # NYX, Blood Moon: her hits finish any enemy (not a boss) left under this share of its health ...
const SIGP_NYX_CRIT := 0.25       # ... and her crits hit this much harder
const SIGP_EMBER_EVERY := 5.0     # EMBER, Inferno: burning ground (Firestorm's) lands under the thickest crowd this often ...
const SIGP_EMBER_R := 60.0        # ... this wide ...
const SIGP_EMBER_LIFE := 4.0      # ... burning this long (her Dragon Breath Specialty already breathes a cone)
const SIGP_ORBIT_EVERY := 4       # ORBIT, Eclipse: every Nth shot is a moon round ...
const SIGP_ORBIT_MULT := 2.3      # ... that hits this much harder and pierces every enemy in its line
const SIGP_GIZMO_DMG := 3.0       # PATCH, Scrap Halo: every gem he grabs flings a scrap bolt at an enemy (hero shots)
const SIGP_TUNDRA_EVERY := 6.0    # TUNDRA, Permafrost: an ice shell grows back this long after it broke; it stops one hit ...
const SIGP_TUNDRA_R := 220.0      # ... and when it breaks, enemies within this far freeze ...
const SIGP_TUNDRA_FREEZE := 1.5   # ... this long (a boss is slowed) ...
const SIGP_TUNDRA_DMG := 3.0      # ... and take this many hero shots
const SIGP_TUNDRA_UP := 0.3        # ... and while the shell holds, his hits do this much more
const SIGP_INK_R := 90.0          # INKWELL, Deep Ink: a coated enemy bursts when it dies: enemies within this far ...
const SIGP_INK_DMG := 4.0         # ... take this many hero shots and are coated in turn (a chain)
const SIGP_MIRAGE_DMG := 0.6      # MIRAGE, Fox Lights: a fox-fire copy flies beside him all fight, firing his shots at this share
const SIGP_BLAZE_KILLS := 15      # BLAZE, Corona: every this many kills he roars by himself ...
const SIGP_BLAZE_R := 900.0       # ... shoving, stunning and burning every enemy in the sky, like his Roar ...
const SIGP_BLAZE_STUN := 0.4      # ... stunned this long (not a boss) ...
const SIGP_BLAZE_DMG := 3.0       # ... and hit for this many hero shots
const SIGP_BLAZE_BURN_T := 1.5    # ... and set burning this long (a light fire: 3% of its health a second, a boss 0.4%)
const SIGP_BLAZE_SHOVE := 30.0     # ... and shoved this far back up the sky (not a boss; his own Roar shoves 90)
# WAVE 1 (2026-12-05; not measured yet)
const SIGP_CINDER_EVERY := 6.0    # CINDER, Bombardment: every this long a big firebomb comes down on the thickest crowd ...
const SIGP_CINDER_R := 110.0      # ... bursting this wide ...
const SIGP_CINDER_DMG := 4.0      # ... for this many hero shots, and sets them burning
const SIGP_TUSK_EVERY := 8.0      # TUSK, Iceberg: every this long a free small Tusk Charge up his lane ...
const SIGP_TUSK_DMG := 2.0        # ... at this many hero shots (his own: 4), stunning 0.6 s
const SIGP_PRISM_EVERY := 5       # PRISM, Spectrum: every this many shots one splits into ...
const SIGP_PRISM_RAYS := 5        # ... this many rays
const SIGP_ARC_EVERY := 7.0       # ARC, Thunderhead: every this long lightning strikes the toughest enemy ...
const SIGP_ARC_DMG := 4.0         # ... for this many hero shots, then jumps on ...
const SIGP_ARC_JUMPS := 4         # ... this many times at 60%
const SIGP_SOLSTICE_EVERY := 5.0  # SOLSTICE, Nebula: every this long a mote wakes by itself
const SIGP_BERG_EVERY := 9.0      # BERG, Ice Age: every this long his aura freezes what is in it ...
const SIGP_BERG_FREEZE := 1.0     # ... this long (a boss is slowed instead)
var _sigp := ""                   # the hero whose signature power is live this fight ("" = none)
var _sigp_t := 0.0                # its timer (Rook, Sparks, Ember, Tundra's regrowth)
var _sigp_vol_t := 0.0            # Rook: what is left of the free Volley
var _sigp_n := 0                  # Orbit: shots counted; Blaze: kills counted
var _sigp_shell := false          # Tundra: the ice shell is up
var _sigp_blocked := 0            # Tundra: hits it stopped this fight (for the checks)
var _sigp_echoes: Array = []      # Hollow: {pos, t, dmg, r} bursts still to come

func _sigp_reset() -> void:
	_sigp = ""
	_sigp_t = 0.0
	_sigp_vol_t = 0.0
	_sigp_n = 0
	_sigp_shell = false
	_sigp_blocked = 0
	_sigp_echoes = []

# Hollow's echoes burst
func _sigp_echo_tick(delta: float) -> void:
	if _sigp_echoes.is_empty():
		return
	var keep: Array = []
	for ec in _sigp_echoes:
		ec.t = float(ec.t) - delta
		if float(ec.t) > 0.0:
			keep.append(ec)
			continue
		for e in enemies:
			if _can_hurt(e) and float(e.hp) > 0.0 and String(e.type) != "crate" and Vector2(e.pos).distance_to(ec.pos) < float(ec.r) + float(e.r) * 0.5:
				_hevo_hurt(e, float(ec.dmg), _sig_id)
		if not _replaying:
			_fx_add("nova", ec.pos, float(ec.r) * 0.8, 0.32, 0.0, 1.9, Heroes.element_color("void"))
	_sigp_echoes = keep

# the signature is taken (from _fuse)
func _sigp_start(id: String) -> void:
	_sigp = id.trim_prefix("sig_")
	_sigp_t = 1.0   # the first one comes at once
	_sigp_n = 0
	_sigp_shell = _sigp == "tundra"

func _sigp_unit() -> float:
	return _hero_unit() * _elem_mult

func _sigp_tick(delta: float) -> void:
	if _sigp == "" or pilot_hp <= 0.0:
		return
	_sigp_vol_t = maxf(_sigp_vol_t - delta, 0.0)
	if _sigp_vol_t > 0.0 and (_ult_kind != "volley" or _ult_live > _sigp_vol_t + 0.1):
		_sigp_vol_t = 0.0   # his own Volley took over: the rest is his
	_sigp_echo_tick(delta)
	_sigp_t -= delta
	if _sigp_t > 0.0:
		return
	match _sigp:
		"rook":   # a free Volley (not while one is running; not where abilities are off: a no-ability bounty)
			_sigp_t = SIGP_ROOK_EVERY
			if _ult_live <= 0.0 and _ability_open() and _sigp_any(9999.0):
				_ult_live = SIGP_ROOK_T
				_ult_kind = "volley"
				_live_ups = 0   # the plain Volley: his ability upgrades (1.3x at 2, pierce at 3) are for his own (review fix 2026-12-04)
				_sigp_vol_t = SIGP_ROOK_T
				if not _replaying:
					_fx_add("nova", soldier_pos, 60.0, 0.4, 0.0, 2.0, Heroes.element_color("ion"))
		"sparks":   # a small Overload
			_sigp_t = SIGP_SPARKS_EVERY
			var pool: Array = enemies.filter(func(e): return _can_hurt(e) and float(e.hp) > 0.0 and String(e.type) != "crate")
			pool.sort_custom(func(a, b): return Vector2(a.pos).distance_squared_to(soldier_pos) < Vector2(b.pos).distance_squared_to(soldier_pos))
			var from: Vector2 = _muzzle_world()
			for i in mini(pool.size(), SIGP_SPARKS_N):
				zaps.append({"a": from, "b": Vector2(pool[i].pos), "life": 0.25, "seed": rng.randf() * 100.0})
				_hevo_hurt(pool[i], _sigp_unit() * SIGP_SPARKS_DMG, _sig_id)
				from = Vector2(pool[i].pos)
		"ember":   # burning ground under the thickest crowd (Firestorm's own patches)
			_sigp_t = SIGP_EMBER_EVERY
			var best = null
			var best_n := 0
			for e in enemies:
				if not _can_hurt(e) or float(e.hp) <= 0.0 or String(e.type) == "crate" or float(e.pos.y) < 40.0:
					continue
				var n := 0
				for o in enemies:
					if float(o.hp) > 0.0 and Vector2(o.pos).distance_squared_to(e.pos) < 4.0 * SIGP_EMBER_R * SIGP_EMBER_R:
						n += 1
				if n > best_n:
					best_n = n
					best = e
			if best == null:
				_sigp_t = 0.5
			elif _fire_patches.size() < 10:
				_fire_patches.append({"pos": Vector2(best.pos), "life": SIGP_EMBER_LIFE, "max": SIGP_EMBER_LIFE, "r": SIGP_EMBER_R, "ph": rng.randf() * TAU, "by": _sig_id})
		"tundra":   # the ice shell grows back
			if not _sigp_shell:
				_sigp_shell = true
				if not _replaying:
					_fx_add("nova", soldier_pos, 46.0, 0.35, 0.0, 1.6, Color(0.75, 0.92, 1.0))
			_sigp_t = 9999.0
		"cinder":   # a big firebomb on the thickest crowd (Carpet Bomb's own look: one bomb, wider)
			var crowd := _sp_crowd()
			if crowd.is_empty():
				_sigp_t = 0.5
			else:
				_sigp_t = SIGP_CINDER_EVERY
				_hk_ab.append({"kind": "bombs", "t": 0.8, "dur": 0.8, "drops": [{"pos": Vector2(crowd.pos), "t": 0.6, "t0": 0.6, "done": false}],
					"dmg": _hero_unit() * SIGP_CINDER_DMG, "napalm": false, "burn": 2.0, "r": SIGP_CINDER_R, "by": _sig_id})
		"tusk":     # a free small barge up his lane
			_sigp_t = SIGP_TUSK_EVERY
			if _ability_open() and _sigp_any(9999.0):
				_hk_ab.append({"kind": "barge", "t": 0.5, "dur": 0.5, "x": soldier_pos.x, "y0": soldier_pos.y, "half": 60.0,
					"dmg": _hero_unit() * SIGP_TUSK_DMG, "stun": 0.6, "hits": {}, "by": _sig_id})
		"arc":      # Thunderhead: lightning on the toughest enemy, then it jumps on
			var big = null
			for e in enemies:
				if _can_hurt(e) and float(e.hp) > 0.0 and String(e.type) != "crate" and float(e.pos.y) > 40.0 and (big == null or float(e.hp) > float(big.hp)):
					big = e
			if big == null:
				_sigp_t = 0.5
			else:
				_sigp_t = SIGP_ARC_EVERY
				_hevo_hurt(big, _sigp_unit() * SIGP_ARC_DMG, _sig_id)
				_hk_jumps(big, SIGP_ARC_JUMPS, _sigp_unit() * SIGP_ARC_DMG * 0.6, 170.0, _sig_id)
				if not _replaying:
					zaps.append({"a": Vector2(big.pos) + Vector2(rng.randf_range(-30.0, 30.0), -260.0), "b": Vector2(big.pos), "life": 0.3, "seed": rng.randf() * 100.0, "col": Shots.colours(_shot_key)[1]})
					_fx_add("nova", Vector2(big.pos), 50.0, 0.3, 0.0, 1.8, Shots.colours(_shot_key)[1])
		"solstice": # Nebula: a mote wakes by itself
			_sigp_t = SIGP_SOLSTICE_EVERY
			_mote_wake(float(_weapon().get("mote_life", 8.0)))
		"berg":     # Ice Age: the aura freezes what is in it
			var fr: float = _aura_r()
			var n_in := 0
			for e in enemies:
				if not _can_hurt(e) or float(e.hp) <= 0.0 or String(e.type) == "crate" or Vector2(e.pos).distance_to(soldier_pos) > fr + float(e.r) * 0.5:
					continue
				n_in += 1
				if _is_boss(e):
					e.slow_t = maxf(float(e.get("slow_t", 0.0)), SIGP_BERG_FREEZE + 1.0)
					e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
				else:
					e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), SIGP_BERG_FREEZE)
			_sigp_t = SIGP_BERG_EVERY if n_in > 0 else 0.5
			if n_in > 0 and not _replaying:
				_fx_add("nova", soldier_pos, fr, 0.4, 0.0, 1.3, Shots.colours(_shot_key)[1])
		_:
			_sigp_t = 9999.0   # the others work on a shot, a hit, a gem or a kill

# anything worth firing at within this far of him
func _sigp_any(r: float) -> bool:
	for e in enemies:
		if _can_hurt(e) and float(e.hp) > 0.0 and String(e.type) != "crate" and Vector2(e.pos).distance_to(soldier_pos) < r:
			return true
	return false

# a shot leaves (from _fire, after his weapon has made it): Orbit's moon round, Mirage's fox-fire copy
func _sigp_shot(nb: Dictionary) -> void:
	match _sigp:
		"orbit":
			_sigp_n += 1
			if _sigp_n % SIGP_ORBIT_EVERY == 0:
				nb.dmg = float(nb.dmg) * SIGP_ORBIT_MULT
				nb.pierce = true
				nb.big = true
				nb["sigx"] = SIGP_ORBIT_MULT
		"prism":   # Spectrum: every 5th shot splits into five
			_sigp_n += 1
			if _sigp_n % SIGP_PRISM_EVERY == 0:
				nb["refract"] = maxi(int(nb.get("refract", 0)), SIGP_PRISM_RAYS)
				nb["refract_dmg"] = maxf(float(nb.get("refract_dmg", 0.0)), 0.4)
				nb.big = true
		"mirage":
			if _phantoms > 0 and _ult_live > 0.0 and _ult_kind == "mirror":
				return   # Mirror Image's copies are firing: his fox-fire copy is one of them
			var pb: Dictionary = nb.duplicate(true)
			pb.pos = soldier_pos + _phantom_off(0) + (Vector2(nb.pos) - soldier_pos) * 0.3
			pb.dmg = float(nb.dmg) * SIGP_MIRAGE_DMG
			pb.hits = []
			pb.big = false
			pb["lane"] = 53
			pb["evo"] = _sig_id
			if String(pb.get("shape", "")) == "stream":
				pb.shape = "pellet"
			bullets.append(pb)

# one of his shots lands (from the bullet loop, just before the enemy's bubble takes its share): Frost's brittle
# cold, Nyx's harder crits, Orbit's moon round. Returns the damage. `cold_before` = the enemy was slowed or frozen
# BEFORE this hit (review fix 2026-12-04: Frost's own shots chill on every hit, so reading it after made his
# "slowed enemies take more" a flat bonus on every shot, the first one and bosses included)
func _sigp_hit(b: Dictionary, e: Dictionary, dmg: float, cold_before: bool) -> float:
	if _sigp == "" or b.get("drone", false) or b.has("src"):
		return dmg
	var add := 0.0
	match _sigp:
		"hollow":   # a shell that bursts: its echo bursts again a moment later
			if float(b.get("splash", 0.0)) > 0.0 and not b.has("evo") and _sigp_echoes.size() < 12:
				_sigp_echoes.append({"pos": Vector2(b.pos), "t": SIGP_HOLLOW_ECHO_T, "dmg": dmg * SIGP_HOLLOW_ECHO, "r": float(b.splash)})
		"frost":
			if cold_before:
				add = dmg * SIGP_FROST_BRITTLE
		"tundra":   # while his ice shell holds he hits harder
			if _sigp_shell:
				add = dmg * SIGP_TUNDRA_UP
		"nyx":
			if b.get("lucky", false):
				add = dmg * SIGP_NYX_CRIT   # (her finishing blow is _sigp_finish, after the hit)
	if b.has("sigx"):
		_lift(_sig_id, minf(dmg, maxf(float(e.hp), 0.0)) * (1.0 - 1.0 / float(b.sigx)))
	if add > 0.0:
		_lift(_sig_id, minf(add, maxf(float(e.hp) - dmg, 0.0) + 1.0))
	return dmg + add

# one of her shots has landed (from the bullet loop, after e.hp took the hit): Nyx's finishing blow. An enemy (not a
# boss, not a crate) her single shot left alive under SIGP_NYX_LINE of its health dies, as a kill of its own under the
# signature's row. Review fix 2026-12-04: it used to raise the hit's own dmg to the enemy's whole remaining health,
# and that bigger number then fed Crit Arc, chain arcs and the other per-hit effects (290 arced instead of 25).
# A bubble still up holds it off, as it holds off her shot.
func _sigp_finish(b: Dictionary, e: Dictionary) -> void:
	if _sigp != "nyx" or b.get("drone", false) or b.has("src") or float(b.get("splash", 0.0)) > 0.0:
		return
	if _is_boss(e) or String(e.type) == "crate" or float(e.get("shield_hp", 0.0)) > 0.0:
		return
	var left: float = float(e.hp)
	if left <= 0.0 or left >= SIGP_NYX_LINE * float(e.hp_max):
		return
	_hevo_hurt(e, left + 1.0, _sig_id)
	if not _replaying:
		_fx_add("impact", Vector2(e.pos), 34.0, 0.3, rng.randf() * TAU, 1.8, Heroes.element_color("nightmare"))

# a hit is about to land on him (from _hurt_pilot): Tundra's ice shell stops it and bursts. true = stopped
func _sigp_block() -> bool:
	if _sigp != "tundra" or not _sigp_shell:
		return false
	_sigp_shell = false
	_sigp_blocked += 1
	_sigp_t = SIGP_TUNDRA_EVERY
	inv_t = maxf(inv_t, 0.4)
	for e in enemies:
		if not _can_hurt(e) or float(e.hp) <= 0.0 or String(e.type) == "crate" or Vector2(e.pos).distance_to(soldier_pos) > SIGP_TUNDRA_R + float(e.r) * 0.5:
			continue
		_hevo_hurt(e, _sigp_unit() * SIGP_TUNDRA_DMG, _sig_id)
		if _is_boss(e):
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), SIGP_TUNDRA_FREEZE + 1.0)
			e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
		else:
			e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), SIGP_TUNDRA_FREEZE)
	if not _replaying:
		_fx_add("nova", soldier_pos, SIGP_TUNDRA_R, 0.45, 0.0, 1.6, Color(0.75, 0.92, 1.0))
		_burst(soldier_pos, 34.0, Color(0.8, 0.95, 1.0), 14)
		Sfx.play("shield")
	return true

# he grabs a gem (Patch): a scrap bolt flies at the nearest enemy
func _sigp_gem() -> void:
	if _sigp != "gizmo":
		return
	var near = null
	var nd := 99999.0
	for e in enemies:
		if not _can_hurt(e) or float(e.hp) <= 0.0 or String(e.type) == "crate":
			continue
		var d: float = Vector2(e.pos).distance_to(soldier_pos)
		if d < nd:
			nd = d
			near = e
	if near == null:
		return
	bullets.append({"pos": Vector2(soldier_pos), "vel": (Vector2(near.pos) - soldier_pos).normalized().rotated(rng.randf_range(-0.4, 0.4)) * 460.0, "dmg": _hero_unit() * SIGP_GIZMO_DMG, "r": 16.0, "tid": int(near.id), "col": "gold",
		"big": false, "pierce": false, "hits": [], "spark": 0, "pierce_left": 0, "frost": false, "rail": false, "lucky": false, "shape": "pellet", "sn": _shot_n, "born": time_alive, "lane": 48,
		"seek": 6.0, "ttl": 1.4, "evo": _sig_id})

# an enemy dies (from _kill): Inkwell's ink burst, Blaze's roar count
func _sigp_kill(e: Dictionary) -> void:
	match _sigp:
		"inkwell":
			if float(e.get("coat_until", 0.0)) <= time_alive:
				return
			for o in enemies:
				if o == e or float(o.hp) <= 0.0 or not _can_hurt(o) or String(o.type) == "crate" or Vector2(o.pos).distance_to(e.pos) > SIGP_INK_R + float(o.r) * 0.5:
					continue
				_hevo_hurt(o, _sigp_unit() * SIGP_INK_DMG, _sig_id)
				_hk_coat(o, maxf(_stain, 0.16), 0.25, false)
			if not _replaying:
				_fx_add("nova", Vector2(e.pos), SIGP_INK_R, 0.35, 0.0, 1.7, Shots.colours(_shot_key)[1])
		"blaze":
			if not _ability_open():
				return   # a no-ability bounty: his free Roar is his ability too (review fix 2026-12-04)
			_sigp_n += 1
			if _sigp_n < SIGP_BLAZE_KILLS or pilot_hp <= 0.0:
				return
			_sigp_n = 0
			for o in enemies:
				if not _can_hurt(o) or float(o.hp) <= 0.0 or String(o.type) == "crate" or Vector2(o.pos).distance_to(soldier_pos) > SIGP_BLAZE_R:
					continue
				_hevo_hurt(o, _sigp_unit() * SIGP_BLAZE_DMG, _sig_id)
				if not _is_boss(o):
					o.pos = Vector2(o.pos) + Vector2(0.0, -minf(SIGP_BLAZE_SHOVE, maxf(float(o.pos.y) - 30.0, 0.0)))
					o.freeze_t = maxf(float(o.get("freeze_t", 0.0)), SIGP_BLAZE_STUN)
				if o.type != "spore":
					o["burn_by"] = _sig_id
					o["burn_by_t"] = time_alive + 3.0
					_ignite(o, SIGP_BLAZE_BURN_T, (0.004 if _is_boss(o) else 0.03) * float(o.hp_max))
			if not _replaying:
				_hk_ab.append({"kind": "roar", "t": 0.6, "dur": 0.6})   # the Roar's own look
				_fx_add("nova", soldier_pos, 140.0, 0.5, 0.0, 2.4, Heroes.element_color("solar"))

# on the fight layer (from _hevo_draw4): Tundra's ice shell
func _sigp_draw() -> void:
	if _sigp == "":
		return
	if _sigp == "tundra" and _sigp_shell and pilot_hp > 0.0:
		var ic := Color(0.75, 0.92, 1.0)
		var br: float = 0.5 + 0.5 * sin(time_alive * 3.0)
		Backdrop.dot(self, soldier_pos, 40.0, Color(ic, 0.08 + 0.04 * br))
		draw_arc(soldier_pos, 38.0, 0.0, TAU, 40, Color(ic, 0.55 + 0.2 * br), 2.0, true)

# on the light layer (from _hk_draw): Mirage's fox-fire copy beside him
func _sigp_draw_fx() -> void:
	if _sigp != "mirage" or pilot_hp <= 0.0 or (_phantoms > 0 and _ult_live > 0.0 and _ult_kind == "mirror"):
		return
	var pp: Vector2 = soldier_pos + _phantom_off(0)
	var pa: float = 0.35 + 0.12 * sin(time_alive * 7.0)
	if not _hk_phantom_pic(pp, pa, 0):
		_fx.draw_circle(pp, 18.0, Color(Shots.colours(_shot_key)[1], 0.16 * pa))

# capture hook: CAP_CALL="_dbg_crowd" (or look_fight.gd LF_CALL) = a crowd of tough bugs in front of him, to show his weapon
func _dbg_crowd() -> void:
	var kinds := ["drifter", "scout", "spitter", "drifter", "scout", "spitter", "drifter", "scout"]
	for i in kinds.size():
		_spawn(kinds[i], Vector2(90.0 + 42.0 * i, 250.0 + 45.0 * (i % 3)))
		var e: Dictionary = enemies[enemies.size() - 1]
		e.hp = 3000.0
		e.hp_max = 3000.0

# capture hook: CAP_CALL="_dbg_crowd_ab" (or look_fight.gd LF_CALL) = the same crowd, then his ability at once (wave 1, B)
func _dbg_crowd_ab() -> void:
	_dbg_crowd()
	_ult_t = 0.0
	_use_ability()

# capture hook: CAP_CALL="_dbg_sigp" = the hero on duty takes his signature at once, with a crowd of tough bugs above him
func _dbg_sigp() -> void:
	_fuse("sig_" + _hero_id)
	var kinds := ["drifter", "scout", "spitter", "drifter", "scout", "spitter", "drifter", "scout"]
	for i in kinds.size():
		_spawn(kinds[i], Vector2(80.0 + 46.0 * i, 300.0 + 50.0 * (i % 3)))
		var e: Dictionary = enemies[enemies.size() - 1]
		e.hp = 5000.0
		e.hp_max = 5000.0
# ==== END SIGNATURE POWERS ====

func _hevo_draw() -> void:
	var gold := Color(1.0, 0.85, 0.4)
	if _thunder:
		for e in enemies:
			var rt: float = float(e.get("rod_t", 0.0))
			if rt <= 0.0:
				continue
			var top: Vector2 = Vector2(e.pos) + Vector2(0.0, -float(e.r) - 14.0)
			if _p2.has("rod"):   # Luna s rod: small, leaning a little, the ball on top catching a spark of light
				var rtx: Texture2D = _p2["rod"]
				var rh: float = 16.0   # a small pin at the top edge of the bug, not across its body (Rudy)
				var rw: float = rh * rtx.get_width() / rtx.get_height()
				draw_set_transform(Vector2(e.pos) + Vector2(float(e.r) * 0.35, -float(e.r) * 0.7), 0.22 + 0.05 * sin(time_alive * 5.0 + float(e.ph)), Vector2.ONE)
				draw_texture_rect(rtx, Rect2(-rw * 0.5, -rh, rw, rh), false, Color(1.7, 1.6, 1.35))
				Backdrop.dot(self, Vector2(0.0, -rh + 1.5), 1.6 + 0.8 * absf(sin(time_alive * 18.0)), Color(1.0, 0.95, 0.7, 0.85))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_line(Vector2(e.pos), top, gold, 3.0, true)   # the rod: a thin gold pin with a ball on top
				Backdrop.dot(self, top, 3.5 + 1.2 * sin(time_alive * 18.0), gold)
			pass   # (the big gold ring that showed the rod s reach is gone, Rudy 2026-11-26: the pin and its arcs say enough)
	for l in _leeches:
		if not l.has("at"):
			continue
		var ang: float = time_alive * 9.0 + float(l.ph)
		if _p2.has("hunter"):   # Luna s hunter machine clinging to the bug: nose in, crawling slowly round it, shaking as it drills
			var ha: float = time_alive * 2.2 + float(l.ph)
			var hp2: Vector2 = Vector2(l.at) + Vector2.RIGHT.rotated(ha) * (float(l.get("hr", 12.0)) * 0.85 + 4.0 + 1.0 * sin(time_alive * 40.0 + float(l.ph)))
			_draw_hunter(hp2, ha + PI, HUNTER_LEN)
			continue
		var p: Vector2 = Vector2(l.at) + Vector2.RIGHT.rotated(ang) * 13.0
		Backdrop.dot(self, p, 8.0, Color(gold, 0.25))
		Backdrop.dot(self, p, 4.5, gold)
		draw_line(p, p - Vector2.RIGHT.rotated(ang + PI / 2.0) * 10.0, Color(gold, 0.6), 2.5, true)
	if _p2.has("hunter"):   # a hunter still in flight: the machine itself rides its bolt of light
		for bl in bullets:
			if bl.get("hunter", false):
				_draw_hunter(Vector2(bl.pos), Vector2(bl.vel).angle(), HUNTER_LEN)

# one hunter (Luna, effects pack 2; painted nose UP), its nose pointing along `ang`, `len` px long
const HUNTER_LEN := 15.0   # small: nothing big over the enemies (Rudy)
func _draw_hunter(at: Vector2, ang: float, length: float) -> void:
	var ht: Texture2D = _p2["hunter"]
	var hw: float = length * ht.get_width() / ht.get_height()
	Backdrop.soft_glow(self, at, length * 0.75, Color(1.0, 0.85, 0.4, 0.5))   # a little gold light under it: it is dark brass on a dark sky
	draw_set_transform(at, ang + PI / 2.0, Vector2.ONE)
	draw_texture_rect(ht, Rect2(-hw * 0.5, -length * 0.5, hw, length), false, Color(1.9, 1.8, 1.5))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_overdrive() -> void:
	if _od_need <= 0:
		return
	var at: Vector2 = soldier_pos + Vector2(-22.0, 40.0)
	var live: bool = _od_t > 0.0
	var k: float = (_od_t / maxf(_od_len, 0.1)) if live else float(_od_k) / float(_od_need)
	_hc.draw_rect(Rect2(at, Vector2(44.0, 4.0)), Color(0.03, 0.05, 0.1, 0.75))
	_hc.draw_rect(Rect2(at, Vector2(44.0 * clampf(k, 0.0, 1.0), 4.0)), Color(1.0, 0.82, 0.3) if live else Color(1.0, 0.55, 0.3, 0.9))

func _draw_streak() -> void:
	if _streak < 3:
		return
	var gold := Color(1.0, 0.82, 0.3)
	var x := FIELD_W - 14.0
	var y := HUD_H + 44.0
	var fs := 22 + int(6.0 * _streak_pop)
	_hc.draw_string(title_font, Vector2(x - 120.0, y), "x%d" % _streak, HORIZONTAL_ALIGNMENT_RIGHT, 120.0, fs, gold)
	_hc.draw_string(hud_font, Vector2(x - 120.0, y + 14.0), "+%d%% coins" % mini(_streak, STREAK_MAX), HORIZONTAL_ALIGNMENT_RIGHT, 120.0, 10, Color(gold, 0.8))
	var k: float = clampf(_streak_t / STREAK_HOLD, 0.0, 1.0)
	_hc.draw_style_box(UIKit.pill(Color(1, 1, 1, 0.12), 2, Vector2.ZERO), Rect2(x - 64.0, y + 20.0, 64.0, 3.0))
	_hc.draw_style_box(UIKit.pill(gold, 2, Vector2.ZERO), Rect2(x - 64.0 * k, y + 20.0, 64.0 * k, 3.0))

# ------------------------------------------------------------------ PLANET HAZARDS (2026-11-10)
# Every planet after the first has its own danger from the world itself, so a new planet feels like
# a new place and not only new bugs: scrap falling out of orbit, eruptions, shard rain, lightning,
# a targeting laser. One mechanic today (a STRIKE): a circle lights up near the hero, closes for
# STRIKE_WARN seconds, then hits everything inside it: the hero, and bugs too, so you can lead
# bugs into it. More often on later planets. Luna art can replace the code circle per planet later.
const HAZARDS := [
	{},
	{"name": "FALLING SCRAP", "col": Color(0.75, 0.8, 0.9), "fx": "strike_scrap"},
	{"name": "ERUPTION", "col": Color(1.0, 0.5, 0.2), "fx": "strike_eruption"},
	{"name": "SHARD RAIN", "col": Color(0.75, 0.55, 1.0), "fx": "strike_shards"},
	{"name": "LIGHTNING", "col": Color(0.45, 0.9, 1.0), "fx": "strike_lightning"},
	{"name": "TARGETING LASER", "col": Color(1.0, 0.3, 0.35), "fx": "strike_laser"},
]
const STRIKE_WARN := 1.7
const STRIKE_R := 48.0
var _strikes: Array = []     # {pos, t}
var _strike_cd := 8.0

func _hazard() -> Dictionary:
	var a := clampi(StageData.area_index(_cstage()), 0, HAZARDS.size() - 1)
	return HAZARDS[a]

func _update_strikes(delta: float) -> void:
	if _preview:
		return
	var hz := _hazard()
	if hz.is_empty():
		return
	var area := StageData.area_index(_cstage())
	if not enemies.is_empty() and _sp.is_empty():   # (SET-PIECES: the planet's hazard waits for a set-piece to end)
		_strike_cd -= delta
	if _strike_cd <= 0.0:
		_strike_cd = maxf(14.0 - area, 8.0) + rng.randf_range(-1.0, 2.0)   # first sweep at 11 - 1.2 x area and 12 + 2 x area damage: the autopilot died at stages 12 and 60
		var p := Vector2(clampf(soldier_pos.x + rng.randf_range(-70.0, 70.0), 50.0, FIELD_W - 50.0), clampf(soldier_pos.y + rng.randf_range(-40.0, 20.0), 140.0, BASE_Y - 60.0))
		_strikes.append({"pos": p, "t": STRIKE_WARN * _warn_mult})
		Sfx.play("warn")
		if not _seen.has("hazard_%d" % area):   # the first one on this planet: say what the circle means (taught once SHOWN: _announce)
			_announce("hazard", [[Vector2(FIELD_W * 0.5, FIELD_H * 0.3), "%s! Leave the circle" % String(hz.name), Color(hz.col).lerp(Color.WHITE, 0.3)]], "hazard_%d" % area)
	var keep: Array = []
	for s in _strikes:
		s.t = float(s.t) - delta
		if float(s.t) > 0.0:
			keep.append(s)
			continue
		# it lands
		var col: Color = hz.col
		var sfx: String = String(hz.get("fx", ""))
		if _fx_tex.has(sfx):   # this planet s own danger lands (Luna, effects pack 2): her burst in its own colours, turned at random, growing fast
			_fx_add(sfx, s.pos, STRIKE_R * 2.1, 0.6, rng.randf() * TAU, 1.35, Color.WHITE)
			_fx_add(sfx, s.pos, STRIKE_R * 1.3, 0.3, rng.randf() * TAU, 1.9, Color(1, 1, 1, 0.7))
		else:
			_fx_add("nova", s.pos, STRIKE_R * 1.6, 0.4, 0.0, 1.6, col)
		_burst(s.pos, STRIKE_R * 0.8, col, 18)
		shake = maxf(shake, 0.35)
		Sfx.play("hull", 1.2)
		if soldier_pos.distance_to(s.pos) <= STRIKE_R:
			_hurt_pilot(8.0 + area)
		for e in enemies:
			if not _is_boss(e) and _can_hurt(e) and e.pos.distance_to(s.pos) <= STRIKE_R + float(e.r):
				e.hp -= 0.4 * float(e.hp_max)
				e.hit_t = HIT_FLINCH_T
	_strikes = keep

# the warning: a faint disc, a ring that closes onto it, the edge brightening as it is about to land
func _draw_strikes() -> void:
	if _strikes.is_empty():
		return
	var col: Color = _hazard().get("col", Color.WHITE)
	for s in _strikes:
		var k: float = 1.0 - float(s.t) / (STRIKE_WARN * _warn_mult)
		Backdrop.dot(self, s.pos, STRIKE_R, Color(col, 0.07 + 0.12 * k))
		draw_arc(s.pos, STRIKE_R, 0.0, TAU, 48, Color(col, 0.5 + 0.5 * k), 2.0, true)
		draw_arc(s.pos, STRIKE_R * (2.2 - 1.2 * k), 0.0, TAU, 48, Color(col, 0.25 + 0.5 * k), 2.0, true)
		for i in 4:
			var a := time_alive * 1.5 + i * PI * 0.5
			draw_line(s.pos + Vector2(cos(a), sin(a)) * STRIKE_R * 0.75, s.pos + Vector2(cos(a), sin(a)) * STRIKE_R, Color(col, 0.8), 2.0, true)

# capture hook (CAP_CALL="_dbg_strike"): a hazard circle closing on the hero and a streak on the HUD
func _dbg_strike() -> void:
	_strikes.append({"pos": soldier_pos + Vector2(30, -10), "t": STRIKE_WARN * 0.6})
	_streak = 12
	_streak_t = STREAK_HOLD

# ------------------------------------------------------------------ SUPPLY DROPS (2026-11-10)
# A decision in the middle of a fight (IDEAS-2026-11-10.md 5). From stage SUPPLY_FROM, at the start
# of every SUPPLY_EVERY-th wave a crate drifts down and hangs in the sky for a few seconds. Shoot it open and
# the fight stops for a choice of two: a mend, a refresh, a medkit, a charged ability, a bounty,
# or a CURSED offer (a big bonus with a price). Leave it and it flies off.
const SUPPLY_FROM := 6
const SUPPLY_STAY := 11.0
const SUPPLY_EVERY := 5   # a crate every fifth wave (waves 3, 8, 13: 3 a long stage); was every third (5 a long stage). Rudy 2026-12-05: "they come out very often"
const SUPPLIES := {
	"patch":   {"name": "Shield patch", "text": "Shield +30%", "icon": "st_def"},
	"refresh": {"name": "Spare deck", "text": "+1 card refresh", "icon": "ic_pack"},
	"medkit":  {"name": "Medkit", "text": "Hero heals 40%", "icon": "st_hp"},
	"charge":  {"name": "Charge", "text": "Ability ready now, wait -25% this stage", "icon": "ic_energy"},
	"bounty":  {"name": "Bounty", "text": "A purse of coins", "icon": "ic_coin"},
	"cursed":  {"name": "Cursed core", "text": "Damage +30%, hero max HP -25%", "icon": "ic_elite", "cursed": true},
}
var _crate_due := -1.0
var _supply_pending := false
var _supply_open := false
var _supply_offer: Array = []
var _supply_panel: Control
var _crate_tex: Texture2D
var _supplies_taken := 0

func _plan_supply() -> void:
	if _preview:
		return
	if stage >= SUPPLY_FROM and wave_index > 0 and wave_index % SUPPLY_EVERY == 3:
		_crate_due = 4.0

func _update_supply(delta: float) -> void:
	if _crate_due >= 0.0:
		_crate_due -= delta
		if _crate_due < 0.0:
			var e := _make_enemy("crate", Vector2(rng.randf_range(80.0, FIELD_W - 80.0), 40.0))
			e.erase("variant")
			e.shield_hp = 0.0
			enemies.append(e)
			_announce("supply", [[Vector2(FIELD_W * 0.5, FIELD_H * 0.26), "SUPPLY DROP!", Color(0.4, 0.95, 0.7)]])
			Sfx.play("card_open")
	if _supply_pending and not picking:
		_supply_pending = false
		if _outro_t >= 0.0:   # a crate broken with the last bug: the fight is over, so no choice stops the winning flight;
			_coins_f += 60.0 + 12.0 * stage   # it pays its Bounty purse, the one offer that still means anything
			coins_earned = int(_coins_f)
			return
		_open_supply()

# the crate: Luna's Uncommon chest, swaying, with a thin health line under it
func _draw_crate(e: Dictionary) -> void:
	if _crate_tex == null:
		_crate_tex = UIKit.ic("chest2_u_closed", "ic_chest_u")
	var s := 54.0
	var leaving: float = clampf((float(e.t) - SUPPLY_STAY + 1.5) / 1.5, 0.0, 1.0)
	draw_set_transform(e.pos, sin(e.t * 2.0) * 0.12, Vector2.ONE)
	Backdrop.dot(self, Vector2.ZERO, 34.0, Color(0.4, 0.95, 0.7, 0.10 * (1.0 - leaving)))
	if _crate_tex != null:
		draw_texture_rect(_crate_tex, Rect2(-s * 0.5, -s * 0.5, s, s), false, Color(1, 1, 1, 1.0 - 0.7 * leaving))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var k: float = clampf(float(e.hp) / maxf(float(e.hp_max), 0.01), 0.0, 1.0)
	draw_rect(Rect2(e.pos.x - 22.0, e.pos.y + 32.0, 44.0, 3.0), Color(1, 1, 1, 0.15))
	draw_rect(Rect2(e.pos.x - 22.0, e.pos.y + 32.0, 44.0 * k, 3.0), Color(0.4, 0.95, 0.7))

func _crate_broken(e: Dictionary) -> void:
	_burst(e.pos, 30.0, Color(0.4, 0.95, 0.7), 16)
	_fx_add("nova", e.pos, 70.0, 0.4, 0.0, 1.8, Color(0.4, 0.95, 0.7))
	Sfx.play("crate")
	_supply_pending = true

func _supply_roll() -> Array:
	var pool: Array = ["patch", "refresh", "medkit", "bounty"]
	if _ability_open():
		pool.append("charge")
	if shield >= shield_max:
		pool.erase("patch")
	if pilot_hp >= pilot_hp_max:
		pool.erase("medkit")
	pool.shuffle()
	var out: Array = [pool[0], pool[1]]
	if rng.randf() < 0.35:
		out[1] = "cursed"
	return out

func _open_supply() -> void:
	picking = true
	_supply_open = true
	dragging = false
	_supply_offer = _supply_roll()
	if _supply_panel == null:
		_supply_panel = Control.new()
		add_child(_supply_panel)
	for c in _supply_panel.get_children():
		c.queue_free()
	_supply_panel.visible = true
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.04, 0.64)
	dim.position = Vector2(0, -_safe_top)
	dim.size = get_viewport_rect().size
	dim.modulate.a = 0.0
	dim.create_tween().tween_property(dim, "modulate:a", 1.0, 0.18)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_supply_panel.add_child(dim)
	var title := UIKit.title("SUPPLY DROP", 24, Color(0.5, 1.0, 0.78), HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(0, FIELD_H * 0.5 - 190)
	title.size = Vector2(FIELD_W, 30)
	_supply_panel.add_child(title)
	var sub := UIKit.label("Take one", 13, UIKit.MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(0, FIELD_H * 0.5 - 158)
	sub.size = Vector2(FIELD_W, 20)
	_supply_panel.add_child(sub)
	var w := 196.0
	var h := 200.0
	var gap := 14.0
	var x0 := FIELD_W * 0.5 - (w * 2.0 + gap) * 0.5
	for i in _supply_offer.size():
		var def: Dictionary = SUPPLIES[_supply_offer[i]]
		var cursed: bool = def.get("cursed", false)
		var col := Color(1.0, 0.4, 0.45) if cursed else Color(0.4, 0.95, 0.7)
		var b := Button.new()
		b.position = Vector2(x0 + i * (w + gap), FIELD_H * 0.5 - 124)
		b.size = Vector2(w, h)
		var nb := UIKit.box(Color(0.055, 0.09, 0.157, 0.97), Color(col, 0.7), 22, 1)
		var pb := UIKit.box(Color(0.094, 0.145, 0.239, 0.97), col, 22, 2)
		for st in ["normal", "hover"]:
			b.add_theme_stylebox_override(st, nb)
		b.add_theme_stylebox_override("pressed", pb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 12.0
		v.offset_right = -12.0
		v.offset_top = 14.0
		v.offset_bottom = -14.0
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 8)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tr := TextureRect.new()
		tr.texture = UIKit.ic(String(def.icon))
		tr.custom_minimum_size = Vector2(0, 64)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
		v.add_child(UIKit.title(String(def.name), 18, col.lerp(Color.WHITE, 0.4), HORIZONTAL_ALIGNMENT_CENTER))
		var tl := UIKit.label(String(def.text), 13, Color(0.85, 0.9, 0.97), HORIZONTAL_ALIGNMENT_CENTER)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(tl)
		b.add_child(v)
		var k: int = i
		b.pressed.connect(func():
			_supply_pick(k)
			_undim())
		_supply_panel.add_child(b)
		b.pivot_offset = Vector2(w, h) * 0.5
		b.scale = Vector2(0.85, 0.85)
		b.modulate.a = 0.0
		var tw := b.create_tween().set_parallel(true)
		tw.tween_property(b, "scale", Vector2.ONE, 0.25).set_delay(0.08 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(b, "modulate:a", 1.0, 0.18).set_delay(0.08 * i)

func _supply_pick(i: int) -> void:
	if not _supply_open or i < 0 or i >= _supply_offer.size():
		return
	var id: String = _supply_offer[i]
	_supply_open = false
	picking = false
	_supplies_taken += 1
	if _supply_panel:
		_supply_panel.visible = false
	Sfx.play("card")
	match id:
		"patch":
			shield = minf(shield + shield_max * 0.3, shield_max)
		"refresh":
			refreshes += 1
		"medkit":
			pilot_hp = minf(pilot_hp + pilot_hp_max * 0.4, pilot_hp_max)
		"charge":
			_ult_t = 0.0
			_ult_cd *= 0.75
		"bounty":
			_coins_f += 60.0 + 12.0 * stage
			coins_earned = int(_coins_f)
		"cursed":
			damage_mult *= 1.3
			pilot_hp_max = maxf(roundf(pilot_hp_max * 0.75), 1.0)
			pilot_hp = minf(pilot_hp, pilot_hp_max)
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)

# capture hook (CAP_CALL="_dbg_supply"): the supply choice
func _dbg_supply() -> void:
	_open_supply()

# ------------------------------------------------------------------ BOSS WEAK POINT (2026-11-10)
# Every boss has a window when it is open: the Hive Mother and the Salvage Queen while they lay or
# release (it was x2 and invisible), the Wrecker while its claw holds a turret. In the window bolts
# hit WEAK_MULT harder and a gold reticle closes on her with the words, so the player knows to pour
# it on. (IDEAS-2026-11-10.md 3.)
const WEAK_MULT := 2.5
var _lefty := false

func _boss_weak(e: Dictionary) -> bool:
	if not _is_boss(e) or not e.get("arrived", false):
		return false
	return float(e.get("laying", 0.0)) > 1.2 or (e.type == "wrecker" and String(e.get("state", "")) == "hold") or (e.type == "thornwing" and e.has("sig"))   # (the Thornwing: while it rears and right after it attacks)

func _draw_weak(e: Dictionary, size: float) -> void:
	if not _boss_weak(e):
		return
	var gold := Color(1.0, 0.82, 0.3)
	var r: float = size * 0.42
	var pulse: float = 0.5 + 0.5 * sin(time_alive * 9.0)
	draw_arc(e.pos, r, 0.0, TAU, 48, Color(gold, 0.55 + 0.4 * pulse), 2.5, true)
	draw_arc(e.pos, r * (1.25 + 0.12 * pulse), 0.0, TAU, 48, Color(gold, 0.25), 1.5, true)
	for i in 4:
		var a := time_alive * 1.2 + i * PI * 0.5
		var d := Vector2(cos(a), sin(a))
		draw_line(e.pos + d * r * 0.7, e.pos + d * r * 1.3, gold, 3.0, true)
	draw_string(title_font, Vector2(e.pos.x - 100.0, e.pos.y - r * 1.3 - 8.0), "WEAK POINT  x%s" % str(WEAK_MULT), HORIZONTAL_ALIGNMENT_CENTER, 200.0, 14, Color(gold, 0.8 + 0.2 * pulse))

# capture hook (CAP_CALL="_dbg_weak"): a boss with her weak point open
func _dbg_weak() -> void:
	enemies.clear()
	wave_queue.clear()
	_spawn("hive_mother")
	enemies[0].pos = Vector2(FIELD_W * 0.5, 230.0)
	enemies[0].arrived = true
	enemies[0].laying = 3.0
	enemies[0].hatched = true

# ------------------------------------------------------------------ EXPEDITION fights (Runs, 2026-11-10)
# A fight that belongs to a run (selected_mode "run"; the map page set run.node). It is short
# (Runs.trim_waves), starts with what the run carries (the cards picked so far, the hero's health,
# the shield and hull as they were left) and hands the result back to the run when it ends.
var run_mode := false
var _run := {}
var _replaying := false   # cards being put back at the start of a run fight: no sound, no shouts

var _rc_on := false       # this Expedition fight plays by the EXPEDITION CARDS (RouteCards): see _run_begin
var _run_node0 := ""      # the stop this fight was (the run's node is cleared when the fight is reported)
var _run_stage0 := 0      # and the stage of the expedition it belonged to

func _run_kind() -> String:
	return String(_run.get("node", "fight"))

# CONTENT, NOT DIFFICULTY: the campaign stage whose sky, hazard, boss manners and element weakness this
# fight shows. Outside an Expedition that is simply `stage`. In an Expedition `stage` is only HOW TOUGH
# the fight is (Runs.diff_stage) and the content comes from the families the run rolled (Runs.content_stage).
func _cstage() -> int:
	return Runs.content_stage(_run) if run_mode else stage

# after the stage is set up: put the run's state back
func _run_begin() -> void:
	var cards: Dictionary = RouteCards.fight_cards(_run, _hero_id) if _rc_on else _run.get("cards", {})
	_replaying = true
	for id in cards:
		for i in maxi(int(cards[id]) - int(card_levels.get(id, 0)), 0):   # only the levels it lacks (the ASCEND hero card is already in hand: an old-style run's cards count it, so it gained a level every fight)
			if Cards.CARDS.has(id) or Cards.FUSIONS.has(id) or Cards.BONDS.has(id):
				_pick_card(String(id))
	_replaying = false
	picking = false
	if _card_panel:
		_card_panel.visible = false
	run_level = 1 + mini(int(_run.get("step", 0)), 6)   # a run is already under way: the first pick is not far off
	if _rc_on:   # EXPEDITION CARDS: the numbers the run s cards give (RouteCards.stats; its caps are there)
		var rs := RouteCards.stats(_run)
		damage_mult *= float(rs.dmg)
		fire_rate_mult *= float(rs.rate)
		pilot_hp_max = roundf(pilot_hp_max * float(rs.hp))
		shield_max *= float(rs.shield)
		hull_max *= float(rs.hull)
		_crit_rate += float(rs.crit)
		_coin_mult *= float(rs.coins)
		_ult_cd *= float(rs.ult)
		_pulse_cd_mult *= float(rs.pulse)
		_base_dr = clampf(_base_dr + float(rs.dr), 0.0, 0.6)
		_second_wind = maxi(_second_wind, int(rs.wind))
	refreshes += int(_run.get("refreshes", 0))
	# FIELD WORKS: what was bolted onto the base during this run (Runs.UPGRADES)
	shield_max *= 1.0 + 0.2 * Runs.boost(_run, "bulwark")
	hull_max *= 1.0 + 0.2 * Runs.boost(_run, "armour")
	_base_dr = clampf(_base_dr + 0.08 * Runs.boost(_run, "armour"), 0.0, 0.6)
	damage_mult *= 1.0 + 0.1 * Runs.boost(_run, "guns")
	pilot_hp_max = roundf(pilot_hp_max * (1.0 + 0.15 * Runs.boost(_run, "medic")))
	_pulse_cd_mult *= pow(0.85, Runs.boost(_run, "capacitor"))
	_ult_cd *= pow(0.85, Runs.boost(_run, "capacitor"))
	_coin_mult *= 1.0 + 0.25 * Runs.boost(_run, "salvage")
	pilot_hp = maxf(roundf(pilot_hp_max * clampf(float(_run.get("hp", 1.0)), 0.05, 1.0)), 1.0)
	shield = shield_max * clampf(float(_run.get("shield", 1.0)), 0.0, 1.0)
	hull = maxf(hull_max * clampf(float(_run.get("hull", 1.0)), 0.05, 1.0), 1.0)

func _run_end(won: bool) -> void:
	var d := _read_save()
	var run: Dictionary = d.get("run", _run)
	_run_node0 = String(run.get("node", _run_kind()))
	_run_stage0 = Runs.stage_i(run)
	Runs.fight_done(run, won, pilot_hp / maxf(pilot_hp_max, 1.0), shield / maxf(shield_max, 1.0), hull / maxf(hull_max, 1.0), card_levels)
	_run = run
	_write_save({"run": run})

# ------------------------------------------------------------------ THE BASE YOU BUILD, in a fight (Base, 2026-11-10)
var _base_slots: Array = ["", "", "", ""]   # the building on each slot ("" = none or the slot is closed)
var _base_repair := 0.0     # Repair Bay: extra share mended after a wave (shield and hull)
const REPAIR_CAP := 0.2     # the most the Repair Bay (and its theme) mends a wave, before its below-half perk doubles it
const ABILITY_FLOOR := 0.5  # the buildings and the lab together at most halve the ability wait (BALANCE.md known problem 14)
var _ult_cd_pre_base := 40.0   # the wait before the buildings and the lab, for ABILITY_FLOOR
var _base_heal := 0.0       # Med Bay: share of the hero's health back after a wave
var _warn_mult := 1.0       # Radar: runner lanes and hazards show this much longer
var _base_perks: Array = []   # buildings at level 5 on the base: their perks (Base.PERKS)
var _dome_used := false      # the Shield Generator's emergency shield went up this fight

# THE BASE IS A LOADOUT (Rudy 2026-11-18, his last word after trying it as cards): the buildings slotted
# on the Base page stand from the first second at their full effect, with their level-5 special and
# their themes. NO building cards in the pick: the cards are for the hero. (A few old base cards, e.g.
# Shield Surge, can still come up, each only when its building stands: see _offer.)
var _bld_menu := {}               # the fielded buildings' levels from the Base page
var _themes_on := {}              # the themes live this fight (Base.THEMES): {theme: 2, 3 or 4}
var _theme_full := ""             # the theme fielded whole ("" = none): its colour on the base, its pulse

func _apply_base(sv: Dictionary) -> void:
	_ult_cd_pre_base = _ult_cd
	_base_repair = 0.0   # these build up with += and *= below: reset each fight (chained stages, Retry, Try)
	_base_heal = 0.0
	_warn_mult = 1.0
	_themes_on = {}
	_theme_full = ""
	_theme_col = Color(0, 0, 0, 0)
	_pulse_cd_mult = 1.0
	_pulse_kind = ""
	_pulse_theme = ""
	_pods = []
	_base_perks = []
	_dome_used = false
	_bld_menu = {}
	_evo_reset()
	for i in Base.SLOTS:
		_base_slots[i] = ""
		_base_levels[i] = 0
		_base_open[i] = false
	if _mods.has("no_turrets"):   # the Base offline twist (trials): every pod dark
		return
	var b := Base.read(sv)
	var su := int(sv.get("stage_unlocked", 1))
	for i in Base.SLOTS:
		_base_open[i] = (Base.slot_open(i, su) or DevTools.on) and not (bounty == "three_slots" and i >= 3)
		var id := String(b.slots[i])
		if not _base_open[i] or id == "" or not Base.BUILDINGS.has(id) or _base_slots.has(id):
			continue
		var lv := maxi(Base.level(b, id), 1)
		_bld_menu[id] = lv
		_base_slots[i] = id
		_base_levels[i] = lv
		_tex["bld_" + id] = Base.pic(id, lv)   # loaded now: a texture first loaded while drawing shows white (the look of its level: Base.tier)
		_pods.append({"mount": i, "pos": Backdrop.pod_pos(i, FIELD_W, BASE_Y), "drop": 1.0, "held_by": -1})
		_bld_apply(id, 1.0 + float(Research.bonus(sv).bld))   # the Research Tree's Workshops: every building's effect a little more
		if lv >= Base.PERK_LEVEL:
			_bld_perk(id)
		if lv >= Base.EVO_LEVEL:
			_bld_evolve(id)
	_bld_themes()
	# what the Core Pulse does: a whole theme's power, else slot 1's shape (Starfall s power is Nova Burst)
	_pulse_theme = _theme_full
	if _pulse_theme == "":
		_pulse_kind = String(_base_slots[0]) if Base.PULSE.has(String(_base_slots[0])) else ""   # slot 1 shapes the Core Pulse
	if _pulse_theme != "":
		_tex["theme_pic"] = Base.theme_icon(_pulse_theme)
	shield = shield_max   # the fight starts with everything full
	hull = hull_max
	pilot_hp = pilot_hp_max

# what a building gives at its Base-page level (`mult` = 1)
func _bld_apply(id: String, mult: float) -> void:
	var a: float = Base.amount(id, int(_bld_menu.get(id, 1))) * mult
	var g := 0.0
	match String(Base.BUILDINGS[id].stat):
		"shield":
			g = shield_max * a
			shield_max += g
			shield = minf(shield + g, shield_max)
		"hull":
			g = hull_max * a
			hull_max += g
			hull = minf(hull + g, hull_max)
			_base_dr = clampf(_base_dr + a * 0.2, 0.0, 0.6)   # Hull Plating also takes the edge off each hit
		"damage":
			damage_mult *= 1.0 + a
		"hp":
			g = roundf(pilot_hp_max * a)
			pilot_hp_max += g
			pilot_hp = minf(pilot_hp + g, pilot_hp_max)
			_base_heal = minf(_base_heal + a * 0.4, 0.2)
		"repair":
			_base_repair += a
		"drone":
			_drone_mult *= 1.0 + a
		"ability":
			_ult_cd /= 1.0 + a
		"warn":
			_warn_mult *= 1.0 + a
		"coins":
			_coin_mult *= 1.0 + a
	# COOLDOWNS FROM LEVELLING: the Reactor's levels also cut the Core Pulse wait (Base.pulse_cut)
	_pulse_cd_mult *= 1.0 - clampf(Base.pulse_cut(id, int(_bld_menu.get(id, 1))) * mult, 0.0, Heroes.CD_NEW_CAP)

# COOLDOWNS FROM LEVELLING (Rudy 2026-12-02; Heroes.CD_*). The hero s level and his weapon s Lv.15 cut
# are already in gs.ability_cd (Heroes.stats), the Reactor s pulse cut in _bld_apply; here the drone
# (once it flies) cuts the pulse. Only these new cuts are capped (Heroes.CD_NEW_CAP each); nothing here
# takes back what the Lab, the Star Chart, the Reactor s ability line or themes give. Cards,
# Expedition boosts and twists come after this and may still go further.
var _cd_drone_cut := 0.0
func _cd_levelling(sv: Dictionary, _gs: Dictionary) -> void:
	_cd_drone_cut = 0.0
	if DroneData.open(sv):
		_cd_drone_cut = DroneData.pulse_cut(int(DroneData.read(sv).level))
		_pulse_cd_mult *= 1.0 - _cd_drone_cut

# a building's special power (Base.PERKS): from Base-page level 5, or from its evolution
func _bld_perk(id: String) -> void:
	if _base_perks.has(id):
		return
	_base_perks.append(id)
	match id:
		"armory": _crit_rate += 0.05
		"medbay": _second_wind = maxi(_second_wind, 1)
		"hangar": _drone_mult *= 1.2
		"reactor": _ult_t = 0.0

# THEMES (Base.THEMES, 2026-12-02; they replace the seven pair links): 2, 3 or 4 of a theme's buildings
# on the base give its bonus for that step, every live theme adds up. All four: the base wears its
# colour and the Core Pulse becomes its power (_pulse_theme_fire).
func _bld_themes() -> void:
	var on: Array = []
	for id in _base_slots:
		if String(id) != "":
			on.append(String(id))
	_themes_on = Base.themes_for(on)
	_theme_full = Base.full_theme_for(on)
	_theme_col = Base.theme_col(_theme_full) if _theme_full != "" else Color(0, 0, 0, 0)
	var fx := Base.theme_bonus_for(on)
	_base_dr = clampf(_base_dr + float(fx.dr), 0.0, 0.6)
	shield_max *= 1.0 + float(fx.shield)
	hull_max *= 1.0 + float(fx.hull)
	pilot_hp_max += roundf(pilot_hp_max * float(fx.hp))
	damage_mult *= 1.0 + float(fx.dmg)
	_crit_rate += float(fx.crit)
	_drone_mult *= 1.0 + float(fx.drone)
	_base_repair = minf(_base_repair * (1.0 + float(fx.mend)), REPAIR_CAP)   # capped like the Med Bay s 0.2 (REVIEW-buildings-2.md)
	_base_heal *= 1.0 + float(fx.mend)
	_ult_cd *= 1.0 - clampf(float(fx.ult), 0.0, 0.6)   # "Ability wait -10%" means 10% off the wait (base.gd FX_SHORT)
	_pulse_cd_mult *= 1.0 - clampf(float(fx.pulse), 0.0, 0.6)
	_coin_mult *= 1.0 + float(fx.coins)

# ------------------------------------------------------------------ BUILDING EVOLUTIONS (Base.EVOS, 2026-11-18)
# A building levelled to Base.EVO_LEVEL (10) on the Base page is EVOLVED: one more thing it does in the
# fight, on top of its numbers and its level-5 perk. Earned in the menu, never a card. Its pod wears a
# slow ring of light (Backdrop pd "evo"). The numbers are first guesses.
const EVO_AEGIS_REACH := 300.0   # Aegis Dome: bugs this far above the base line or lower are caught in the burst
const EVO_FORGE_EVERY := 12      # War Forge: every Nth hero shot is a sure crit
const EVO_LODE_EVERY := 10       # Mother Lode: every Nth coin picked up...
const EVO_LODE_MULT := 5.0       # ...is worth this many
var _bld_evo: Array = []         # the evolved buildings standing on the base this fight
var _evo_drone_rate := 1.0       # Carrier Deck: the gun drone fires this much faster
var _evo_pulse := 0.0            # Overdrive Core: the Core Pulse stands this much longer
var _evo_plate_wave := -1        # Bastion Plate: the wave whose first hit it has already swallowed
var _evo_ward_wave := -1         # Trauma Ward: the wave it has already been used in
var _evo_mend_t := 0.0           # Nanoforge: seconds toward the next 1%
var _evo_coin_n := 0             # Mother Lode: coins picked up this stage
var _evo_forge_ping := -9.0      # War Forge: when its pod last flashed (a rifle would flash it without end)

func _evo_reset() -> void:
	_bld_evo = []
	_evo_drone_rate = 1.0
	_evo_pulse = 0.0
	_evo_plate_wave = -1
	_evo_ward_wave = -1
	_evo_mend_t = 0.0
	_evo_coin_n = 0
	_evo_forge_ping = -9.0

# called from _apply_base for a fielded building at level 10
func _bld_evolve(id: String) -> void:
	if _bld_evo.has(id) or not Base.EVOS.has(id):
		return
	_bld_evo.append(id)
	match id:
		"hangar": _evo_drone_rate = 1.25
		"reactor": _evo_pulse = 2.0

# Aegis Dome: the shield just broke. Bugs near the base are stunned 3 s and lose a fifth of their
# health (a boss is only slowed).
func _evo_aegis() -> void:
	if not _bld_evo.has("shield_gen"):
		return
	_pod_ping("shield_gen")
	var eye := Backdrop.core_eye(FIELD_W, BASE_Y)
	for e in enemies:
		if e.pos.y < BASE_Y - EVO_AEGIS_REACH or not _can_hurt(e):
			continue
		if _is_boss(e):
			e.slow = 0.4
			e.slow_t = 3.0
			continue
		e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 3.0)
		var dmg: float = 0.2 * float(e.hp_max)
		e.hp -= dmg
		e.hit_t = HIT_FLINCH_T
		_count_dmg("base", dmg, e)
	_fx_add("nova", eye, 340.0, 0.7, 0.0, 2.6, Color(0.31, 0.88, 1.0))
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	shake = maxf(shake, 0.5)

# Bastion Plate: true = this hit on the base is the first of its wave and does nothing
func _evo_plate() -> bool:
	if not _bld_evo.has("plating") or _evo_plate_wave == wave_index:
		return false
	_evo_plate_wave = wave_index
	_pod_ping("plating")
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	Sfx.play("shield", 1.3)
	return true

# War Forge: true on every 12th hero shot (it is then a sure crit)
func _evo_forge() -> bool:
	if not _bld_evo.has("armory") or _shot_n % EVO_FORGE_EVERY != 0:
		return false
	if time_alive - _evo_forge_ping > 2.0:
		_evo_forge_ping = time_alive
		_pod_ping("armory")
	return true

# Mother Lode: what this coin pickup is worth (x5 on every 10th)
func _evo_lode(g: Dictionary) -> float:
	if not _bld_evo.has("refinery"):
		return 1.0
	_evo_coin_n += 1
	if _evo_coin_n % EVO_LODE_EVERY != 0:
		return 1.0
	_pod_ping("refinery")
	_float_text(Vector2(g.pos) + Vector2(0, -18), "x%d" % int(EVO_LODE_MULT), Color(1.0, 0.85, 0.35))
	return EVO_LODE_MULT

# every frame: Nanoforge, Trauma Ward, Deep Scan
func _evo_tick(delta: float) -> void:
	if _bld_evo.is_empty() or _preview or game_over or stage_cleared:
		return
	# Nanoforge: a standing shield mends itself, 1% every 4 s, once no hit has landed for 8 s
	if _bld_evo.has("repair_bay") and shield > 0.0 and shield < shield_max and hit_t > 8.0:
		_evo_mend_t += delta
		if _evo_mend_t >= 4.0:
			_evo_mend_t = 0.0
			shield = minf(shield + shield_max * 0.01, shield_max)
			_pod_ping("repair_bay")
	else:
		_evo_mend_t = 0.0
	# Trauma Ward: once a wave, a hero under 30% health gets 15% back
	if _bld_evo.has("medbay") and _evo_ward_wave != wave_index and pilot_hp > 0.0 and pilot_hp < pilot_hp_max * 0.3:
		_evo_ward_wave = wave_index
		var back: float = roundf(pilot_hp_max * 0.15)
		pilot_hp = minf(pilot_hp + back, pilot_hp_max)
		_pod_ping("medbay")
		_fx_add("nova", soldier_pos, 70.0, 0.4, 0.0, 1.6, Color(1.0, 0.45, 0.5))
		_float_text(soldier_pos + Vector2(0, -56), "TRAUMA WARD +%d" % int(back), Color(1.0, 0.6, 0.65), true)
	# Deep Scan: a runner is scanned as it arrives and comes in at half health
	if _bld_evo.has("radar"):
		for e in enemies:
			if e.has("runner") and not e.has("scanned"):
				e.scanned = true
				e.hp = float(e.hp) * 0.5
				_pod_ping("radar")
				pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)

# With the turrets gone the hero does all the shooting. The turrets did nothing on the first
# stages and about a third of the damage from planet 3 on (16 g sweeps), so bug health comes down by
# that share: nothing to stage 5, sliding to NO_TURRET_HP by stage 20. First sweep without this:
# stages 30 and 60 lost by wave 4 with the hull at zero.
const NO_TURRET_HP := 0.64
func _no_turret_hp() -> float:
	return lerpf(1.0, NO_TURRET_HP, clampf((stage - 5) / 15.0, 0.0, 1.0))

# ------------------------------------------------------------------ THE SUPPORT DRONE (DroneData.SUPPORT, 2026-11-10)
# A second drone on the hero's other side that does a job instead of shooting: the Guard blocks a
# hit on the hero now and then, the Collector brings pickups in, the Medic mends him. It flies only
# while a Hangar stands on the base; the Hangar's level sets how good it is.
var _sup := ""
var _sup_lvl := 1
var _sup_p := Vector2.ZERO
var _sup_guard_t := 0.0
var _sup_flash := 0.0

func _setup_support(sv: Dictionary) -> void:
	# the Hangar this FIGHT fields (_apply_base ran first): a Base offline twist or a dark slot 4 grounds the drone too (night round 5)
	_sup = String(DroneData.read(sv).get("support", "")) if (_drone_on and (_base_slots.has("hangar") or (DevTools.on and not _mods.has("no_turrets")))) else ""
	_sup_lvl = maxi(int(_bld_menu.get("hangar", DroneData.hangar_level(sv))), 1)
	_sup_p = Vector2.ZERO
	_sup_guard_t = 3.0
	if _sup != "":
		_tex["sup"] = load("res://drone/%s.png" % String(DroneData.SUPPORT[_sup].art))

func _update_support(delta: float) -> void:
	if _sup == "":
		return
	_sup_flash = maxf(_sup_flash - delta * 2.5, 0.0)
	var tgt := soldier_pos + Vector2(42.0, 12.0 + sin(time_alive * 3.0 + 1.6) * 3.0)
	_sup_p = tgt if _sup_p == Vector2.ZERO else _sup_p.lerp(tgt, minf(1.0, delta * 7.0))
	match _sup:
		"shield":
			_sup_guard_t = maxf(_sup_guard_t - delta, 0.0)
		"collector":
			var reach := DroneData.collect_reach(_sup_lvl)
			for g in gems:
				if Vector2(g.pos).distance_to(_sup_p) < reach:
					g.pos = Vector2(g.pos).move_toward(soldier_pos, 320.0 * delta)
		"medic":
			if pilot_hp < pilot_hp_max:
				pilot_hp = minf(pilot_hp + pilot_hp_max * DroneData.medic_rate(_sup_lvl) * delta, pilot_hp_max)

# the Guard takes a hit meant for the hero; true = blocked
func _support_blocks() -> bool:
	if _sup != "shield" or _sup_guard_t > 0.0:
		return false
	_sup_guard_t = DroneData.guard_every(_sup_lvl)
	_sup_flash = 1.0
	inv_t = maxf(inv_t, 0.4)
	_fx_add("nova", soldier_pos, 60.0, 0.35, 0.0, 1.6, Color(0.31, 0.88, 1.0))
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	Sfx.play("shield")
	return true

func _draw_support() -> void:
	if _sup == "" or not _tex.has("sup"):
		return
	var tx: Texture2D = _tex["sup"]
	var col: Color = DroneData.SUPPORT[_sup].col
	var s := 26.0
	var h: float = s * tx.get_height() / tx.get_width()
	draw_set_transform(_sup_p, sin(time_alive * 1.3) * 0.08, Vector2.ONE)
	draw_texture_rect(tx, Rect2(-s * 0.5, -h * 0.5, s, h), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _sup == "shield":
		# its bubble round the hero: bright when a block is ready, a thin arc filling while it recharges
		var k: float = 1.0 - _sup_guard_t / DroneData.guard_every(_sup_lvl)
		if _sup_guard_t <= 0.0:
			draw_arc(soldier_pos, 34.0, 0.0, TAU, 40, Color(col, 0.35 + 0.15 * sin(time_alive * 4.0)), 1.5, true)
		else:
			draw_arc(soldier_pos, 34.0, -PI / 2.0, -PI / 2.0 + TAU * k, 40, Color(col, 0.2), 1.5, true)
	elif _sup == "medic" and pilot_hp < pilot_hp_max:
		draw_line(_sup_p, soldier_pos + Vector2(0, -10), Color(col, 0.35 + 0.2 * sin(time_alive * 8.0)), 1.5, true)
	if _sup_flash > 0.0:
		draw_arc(soldier_pos, 34.0 + 16.0 * (1.0 - _sup_flash), 0.0, TAU, 40, Color(col, _sup_flash), 2.5, true)

# THE LOSS POINTS AT THE FIX (sweep 2026-12-02, first-30-minutes review): the hero upgrade he can pay for right now,
# for the hero on duty ({} = none): the loss card's gold line says it and its gold button takes him there
func _loss_fix() -> Dictionary:
	var d := _read_save()
	var h := Heroes.read(d)
	var hid := _hero_id if Heroes.ROSTER.has(_hero_id) and Heroes.owned(h, _hero_id) else Heroes.selected(h)
	var nm := String(Heroes.ROSTER[hid].name)
	var lv := Heroes.level(h, hid)
	var cap := Heroes.level_cap(h, hid)
	# AN EMPTY BASE SLOT FIRST (FIRST-HOUR FIXES (d): the first-hour run lost nine fights from stage 6 with the free slot
	# never built and the coins for it in hand): the gold button opens the Base tab
	if Goals.free_slot_build(d):
		return {"hero": hid, "page": 1, "slot": Goals.free_slot(d), "tip": "Build on the free base slot, then try again.", "button": "Build on the base"}
	if lv < cap and Heroes.can_level(d, h, hid):
		return {"hero": hid, "tip": "Level up %s, then try again." % nm, "button": "Level up %s" % nm}
	if lv >= cap and Heroes.tier(h, hid) < Gates.MAX_STAR and Heroes.why_not_evolve(h, hid, d) == "":
		return {"hero": hid, "tip": "Ascend %s, then try again." % nm, "button": "Ascend %s" % nm}
	return {}

# The one helpful line on a lost campaign stage: the upgrade he can pay for right now, else what
# went wrong in the fight (the boss's weak point, the hero falling, the base falling).
func _loss_tip(fight_only: bool = false) -> String:   # fight_only: skip the upgrade line (the gold button already says it)
	var d := _read_save()
	# SHORT TIPS (Rudy 2026-12-02: "Hit her weak point while it glows" - one short line, more of that kind)
	var fix := {} if fight_only else _loss_fix()
	if not fix.is_empty():
		return String(fix.tip)
	if StageData.boss_kind(stage) != "" and wave_index >= waves.size() - 1:
		return ["Hit her weak point while it glows.", "Save your ability for the boss."].pick_random()
	if pilot_hp <= 0.0:
		return ["Keep moving: dodge their shots.", "Save your ability for a crowd.", "Stay out of their line of fire."].pick_random()
	var base_tips: Array = ["Catch the low enemies first.", "Stop runners before they reach the base.", "Tap the core when the base is in trouble."] if Base.pulse_open(d) else ["Catch the low enemies first.", "Stop runners before they reach the base."]
	if Unlocks.open(d, "turrets"):
		base_tips.append("Buildings make the base tougher.")
	return String(base_tips.pick_random())

# THE FIRST FIGHT'S HINT (first-stages check, 2026-11-10): on stage 1, until it has been seen once,
# two short lines under the hero say how to play, because nothing else does (the tip boxes are off).
var _move_tip := 0.0

func _draw_move_tip() -> void:
	if _move_tip <= 0.0:
		return
	var a: float = clampf(_move_tip, 0.0, 1.0) * clampf((7.0 - _move_tip) * 2.0, 0.0, 1.0)
	var y: float = soldier_pos.y + 64.0
	_hc.draw_string(title_font, Vector2(0, y), "HOLD TO FIRE, DRAG TO FLY", HORIZONTAL_ALIGNMENT_CENTER, FIELD_W, 18, Color(1, 1, 1, a))
	_hc.draw_string(hud_font, Vector2(0, y + 20.0), "Fly under the enemies and keep firing.", HORIZONTAL_ALIGNMENT_CENTER, FIELD_W, 12, Color(0.8, 0.86, 0.95, a))

# ---- THE CORE BASE in the fight (Backdrop.draw_core_base; stand-in shapes until Luna's art).
# A pod flashes when its building does something you can see: _pod_ping(id).
var _base_levels: Array = [0, 0, 0, 0]
var _base_open: Array = [false, false, false, false]
var _pod_ping_t: Array = [-9.0, -9.0, -9.0, -9.0]
var _pods: Array = []   # {mount, pos, drop, held_by}: the built pods, for the Wrecker to grab (it took turrets once)
var _theme_col := Color(0, 0, 0, 0)   # a whole theme fielded: its colour on the core, the pod rims and the shield (alpha 0 = none)
var _pulse_cd_mult := 1.0     # themes, cards and run boosts shorten the Core Pulse s recharge

func _pod_held(i: int) -> bool:
	for p in _pods:
		if int(p.mount) == i and int(p.held_by) >= 0:
			for e in enemies:
				if int(e.id) == int(p.held_by):
					return true
	return false

func _pod_ping(id: String) -> void:
	var i := _base_slots.find(id)
	if i >= 0:
		_pod_ping_t[i] = time_alive

func _draw_core_base() -> void:
	var pods: Array = []
	for i in Base.SLOTS:
		var id: String = _base_slots[i]
		var pd := {"open": _base_open[i], "level": _base_levels[i], "flash": 1.0 - (time_alive - float(_pod_ping_t[i])) / 0.7}
		pd["gold"] = id != "" and _bc_of.has(id)
		pd["evo"] = id != "" and _bld_evo.has(id)
		if id != "":
			pd["col"] = Color(1.0, 0.35, 0.3) if _pod_held(i) else Base.BUILDINGS[id].col
			pd["tex"] = _tex.get("bld_" + id)
		pods.append(pd)
	Backdrop.draw_core_base(self, FIELD_W, BASE_Y, FIELD_H, time_alive, pods, shield / maxf(shield_max, 1.0), _theme_col)
	if _bcards.has("arc_tether") and _near_base():   # Arc Tether: a thin gold line from the core to the hero while it is live
		draw_line(Vector2(FIELD_W * 0.5, BASE_Y - 34.0), soldier_pos, Color(1.0, 0.85, 0.4, 0.3 + 0.15 * sin(time_alive * 9.0)), 1.5, true)
	if _bcards.has("coolant_vent"):   # Coolant Vent: a cold line marks where bugs slow down, with specks of frost drifting down from it
		var cy: float = BASE_Y - BC_ZONE
		if _p2.has("coolant_mist"):   # Luna s band of freezing mist laid on its side along that line, two layers drifting against each other
			draw_set_transform(Vector2(-30.0, cy + 6.0), PI * 0.5, Vector2.ONE)
			_p1_strip(_p2["coolant_mist"], FIELD_W + 60.0, 64.0, time_alive * 9.0, Color(0.85, 0.97, 1.0, 0.95))
			draw_set_transform(Vector2(-30.0, cy + 20.0), PI * 0.5, Vector2(-1.0, 1.0))
			_p1_strip(_p2["coolant_mist"], FIELD_W + 60.0, 96.0, -time_alive * 6.0 + 71.0, Color(0.85, 0.97, 1.0, 0.6))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		var seg: float = 14.0
		var off: float = fmod(time_alive * 10.0, seg * 2.0)
		var x: float = -off
		while x < FIELD_W:
			draw_line(Vector2(maxf(x, 0.0), cy), Vector2(minf(x + seg, FIELD_W), cy), Color(0.55, 0.9, 1.0, 0.22), 1.0)
			x += seg * 2.0
		for i in 14:
			var fx: float = fmod(37.0 + i * 71.3 + sin(time_alive * 0.7 + i) * 9.0, FIELD_W)
			var k: float = fmod(time_alive * 0.22 + i * 0.173, 1.0)
			Backdrop.dot(self, Vector2(fx, cy + k * (BC_ZONE - 40.0)), 1.4, Color(0.75, 0.95, 1.0, 0.45 * (1.0 - k)))

# ------------------------------------------------------------------ BASE CARDS (Rudy 2026-11-18)
# One card per building on the base (Cards "bcard"), taken once, from in-fight level 4. Each changes
# what its building DOES in the fight, and its pod turns gold. The numbers are first guesses.
const BC_NEAR := 170.0      # "close to the base": the hero this far above the base line or lower
const BC_ZONE := 230.0      # Coolant Vent / Guard Wing: bugs this far above the base line or lower
var _bcards: Array = []     # base cards taken this stage
var _bc_of := {}            # building -> its card, once taken
var _bc_kills := 0          # Field Repairs: kills toward the next mend
var _bc_lock := 0           # Target Lock: marks left to hand out this wave
var _bc_heal_t := 0.0
var _bc_gun_t := 0.0
var _bc_ref_t := 0.0

func _bc_reset() -> void:
	_bonds = []
	_bond_seen = {}
	_mend_acc = 0.0
	_gw_t = 0.0
	_gw_flash = 0.0
	_gw_aim = -PI / 2.0
	_bond_t = 0.0
	_rod_n = 0
	_echo = false
	_bcards = []
	_bc_of = {}
	_bc_kills = 0
	_bc_lock = 0
	_bc_heal_t = 0.0
	_bc_gun_t = 0.0
	_bc_ref_t = 0.0

func _near_base() -> bool:
	return soldier_pos.y > BASE_Y - BC_NEAR

func _bc_take(id: String) -> void:
	if _bcards.has(id):
		return
	_bcards.append(id)
	var bid := String(Cards.CARDS[id].building)
	_bc_of[bid] = id
	_pod_ping(bid)
	var pod := _base_slots.find(bid)
	if pod >= 0 and not _replaying:
		var at: Vector2 = Backdrop.pod_pos(pod, FIELD_W, BASE_Y)
		pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
		_fx_add("nova", at, 24.0, 0.5, 0.0, 2.4, Color(1.0, 0.82, 0.32))

# a shot the base fires by itself (Reflective Barrier, Guard Wing)
func _bc_shot(from: Vector2, e: Dictionary, dmg: float, drone: bool, big: bool) -> void:
	var dir: Vector2 = (Vector2(e.pos) - from).normalized()
	_shard_q.append({"pos": from, "vel": dir * 760.0, "dmg": dmg, "r": 10.0, "tid": -2, "col": "cyan",
		"big": big, "pierce": false, "hits": [], "spark": 0, "pierce_left": 0, "frost": false, "rail": false, "lucky": false, "shape": "pellet", "sn": 0,
		"born": time_alive, "lane": 80, "ttl": 1.2, "weld": 0, "drone": drone})

# Reflective Barrier (Shield Generator): a hit on the shield fires a bolt back at the bug nearest the base
func _bc_reflect() -> void:
	if time_alive - _bc_ref_t < 0.2:
		return
	var from := Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY)
	var best = null
	var bd := 460.0
	for o in enemies:
		if float(o.hp) > 0.0 and _can_hurt(o) and o.type != "crate" and Vector2(o.pos).distance_to(from) < bd:
			bd = Vector2(o.pos).distance_to(from)
			best = o
	if best == null:
		return
	_bc_ref_t = time_alive
	_bc_shot(from, best, float(_weapon().damage) * damage_mult * 2.0, false, true)
	if _bonds.has("mirror_dome"):   # the bolt bounces on, and takes the hero's element
		_shard_q[-1]["rico"] = 3
		_bond_flavour(_shard_q[-1])
		if _bond_sign("mirror_dome", 0.6, false):   # Mirror Dome (bond): the bolt leaves the dome in a gold flash
			_fx_add("nova", from, 22.0, 0.3, 0.0, 2.2, BOND_GOLD)
	_pod_ping("shield_gen")

# Spiked Hull (Hull Plating): the bug that hit the base blasts the bugs near it
func _bc_spikes(at: Vector2) -> void:
	var dmg: float = float(_weapon().damage) * damage_mult * 3.0
	for o in enemies:
		var d: float = Vector2(o.pos).distance_to(at)
		if d > 1.0 and d < 110.0 and float(o.hp) > 0.0 and _can_hurt(o) and o.type != "crate":
			o.hp -= dmg
			o.hit_t = HIT_FLINCH_T
			stat_pilot_dmg += dmg
	_fx_add("nova", at, 60.0, 0.4, 0.0, 2.0, Color(1.0, 0.7, 0.35))
	_pod_ping("plating")

func _bc_tick(delta: float) -> void:
	if _preview or (_bcards.is_empty() and _bonds.is_empty()):
		return
	if _bonds.has("carrier_strike"):
		_bond_t += delta
		if _bond_t >= 6.0:
			_bond_t = 0.0
			_bond_carrier()
	if _bcards.has("low_orbit_care") and pilot_hp > 0.0:   # Med Bay: health while he stays close to the base
		if _near_base():
			_bc_heal_t += delta
			if _bc_heal_t >= 2.0:
				_bc_heal_t = 0.0
				if pilot_hp < pilot_hp_max:
					pilot_hp = minf(pilot_hp + pilot_hp_max * 0.01, pilot_hp_max)
					_float_text(soldier_pos + Vector2(0, -44), "+%d" % maxi(1, roundi(pilot_hp_max * 0.01)), Color(0.5, 1.0, 0.6))
					_pod_ping("medbay")
		else:
			_bc_heal_t = 0.0
	if _bcards.has("coolant_vent"):   # Refinery: bugs close to the base are slowed
		for e in enemies:
			if Vector2(e.pos).y > BASE_Y - BC_ZONE and not _is_boss(e):
				e["slow_t"] = maxf(float(e.get("slow_t", 0.0)), 0.3)
				e["slow"] = maxf(float(e.get("slow", 0.0)), 0.25)
	if _bcards.has("guard_wing"):   # Hangar: its guard drone shoots the lowest bug that comes near the base
		_bc_gun_t += delta
		_gw_t += delta
		_gw_flash = maxf(_gw_flash - delta, 0.0)
		var low = null
		var ly: float = BASE_Y - BC_ZONE
		for e in enemies:
			if float(e.hp) > 0.0 and _can_hurt(e) and e.type != "crate" and Vector2(e.pos).y > ly:
				ly = Vector2(e.pos).y
				low = e
		var gp := _guard_pos()
		# it turns toward what it is about to shoot, and back to straight up when the sky near the base is clear
		_gw_aim = _turn_toward(_gw_aim, (Vector2(low.pos) - gp).angle() if low != null else -PI / 2.0, delta * 7.0)
		if low != null and _bc_gun_t >= 0.55:
			_bc_gun_t = 0.0
			_gw_flash = 0.12
			_bc_shot(gp + Vector2.from_angle(_gw_aim) * 10.0, low, float(_weapon().damage) * damage_mult * 0.72, true, false)   # the drone s bonuses are applied once, on the hit (they were in here too, so they counted twice; 0.72 = the old 0.6 with a plain Hangar)

# GUARD WING's drone (2026-11-18): a small second drone over the Hangar pod, so the card has a body.
# Luna's Scout picture at about 60% of the hero's drone, tinted a little gold; it bobs, turns to its
# target, and its shots leave from it with the blaster's flash.
const GW_W := 30.0
var _gw_t := 0.0
var _gw_aim := -PI / 2.0
var _gw_flash := 0.0

func _guard_pos() -> Vector2:
	var pod := _base_slots.find("hangar")
	return Backdrop.pod_pos(maxi(pod, 0), FIELD_W, BASE_Y) + Vector2(sin(_gw_t * 0.9) * 3.0, -50.0 + sin(_gw_t * 2.2) * 3.0)

func _draw_guard() -> void:
	if not _bcards.has("guard_wing") or not _tex.has("body_scout"):
		return
	var tx: Texture2D = _tex["body_scout"]
	var h: float = GW_W * tx.get_height() / tx.get_width()
	draw_set_transform(_guard_pos(), _gw_aim + PI / 2.0, Vector2.ONE)   # the painted drones face up
	draw_texture_rect(tx, Rect2(-GW_W * 0.5, -h * 0.5, GW_W, h), false, Color(1.0, 0.92, 0.68))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_guard_light() -> void:   # on the light layer: a faint gold light under it (it is dark art over a dark base), and its muzzle flash
	if not _bcards.has("guard_wing") or not _tex.has("body_scout"):
		return
	Backdrop.soft_glow(_fx, _guard_pos(), 26.0, Color(1.0, 0.82, 0.32, 0.28 + 0.08 * sin(_gw_t * 3.0) + 2.0 * _gw_flash))
	if _gw_flash <= 0.0:
		return
	var ft: Texture2D = _fx_tex["drone_flash_blaster"]
	var fw := 20.0
	var fh: float = fw * ft.get_height() / ft.get_width()
	_fx.draw_set_transform(_guard_pos() + Vector2.from_angle(_gw_aim) * 13.0, _gw_aim, Vector2.ONE)
	_fx.draw_texture_rect(ft, Rect2(0, -fh * 0.5, fw, fh), false, Color(1.0, 0.9, 0.62, _gw_flash / 0.12))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ------------------------------------------------------------------ BONDS (Rudy 2026-11-18)
# A building on the base + its paired attack card at Cards.BOND_AT levels = a special evolution,
# offered FIRST on the next evolution pick (Cards.BONDS). What a bond fires takes the hero's element.
var _bonds: Array = []      # bonds taken this stage
var _bond_t := 0.0          # Carrier Strike: seconds since its last volley
var _rod_n := 0             # Lightning Rod: volleys since its last arc
var _echo := false          # Arsenal Volley: the second firing is under way

# A bond effect just fired: its pod blinks, at most once every `gap` seconds. True when this firing is
# the one to show (the caller adds its own small gold flash, or one short gold text at a 4 s gap).
const BOND_GOLD := Color(1.0, 0.82, 0.32)
var _bond_seen := {}        # bond -> time_alive of its last sign
var _mend_acc := 0.0        # Mending Volley: health given since its last number

func _bond_sign(id: String, gap: float, ping: bool = true) -> bool:
	if time_alive - float(_bond_seen.get(id, -99.0)) < gap:
		return false
	_bond_seen[id] = time_alive
	if ping:
		_pod_ping(String(Cards.BONDS[id].building))
	return true

func _fielded() -> Array:
	return _base_slots.filter(func(s): return String(s) != "")

func _evo_any() -> bool:
	return not Cards.bonds_open(card_levels, _fielded()).is_empty() or not Cards.evos_ready(_hero_id, _hero_lv, card_levels, _drone_on).is_empty()

# no evolution taken yet, ever: none in this fight, none in the hero-quest tallies (they count every fight's
# evolutions at its end, HeroQuests "evolve"): the lone evolution's title says "YOUR FIRST EVOLUTION"
func _first_evo() -> bool:
	for cid in card_levels:
		if Cards.is_evo(String(cid)):
			return false
	var sv := _read_save()
	for hid in Heroes.ROSTER:
		if HeroQuests.count(sv, String(hid), "evolve") > 0:
			return false
	return true

func _bond(id: String) -> void:
	if _bonds.has(id):
		return
	_bonds.append(id)
	var bid := String(Cards.BONDS[id].building)
	_bc_of[bid] = id   # the pod turns gold for a bond too
	_pod_ping(bid)
	if _replaying:
		return
	var pink: Color = Cards.COLOR.fusion
	var pod := _base_slots.find(bid)
	var at: Vector2 = Backdrop.pod_pos(maxi(pod, 0), FIELD_W, BASE_Y)
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	_fx_add("nova", at, 30.0, 0.6, 0.0, 2.6, pink)
	_fx_add("nova", soldier_pos, 60.0, 0.5, 0.0, 2.2, pink)
	zaps.append({"a": at, "b": soldier_pos, "life": 0.35, "seed": rng.randf() * 100.0})
	shake = maxf(shake, 0.3)
	Sfx.play("level", 1.3)

# the hero's element on a shot a bond fires: frost chills, fire burns, sparks arc, Nyx marks, Hollow drains, Rook hits harder
func _bond_flavour(nb: Dictionary) -> void:
	match _bolt_set:
		"frost": nb["frost"] = true
		"solar": nb["burn"] = true
		"scavenger": nb["spark"] = maxi(int(nb.get("spark", 0)), 1)
		"nightmare": nb["marks"] = 0.7
		"void": nb["heal"] = maxf(float(nb.get("heal", 0.0)), 0.003)
		_: nb["dmg"] = float(nb.dmg) * 1.2

# Lightning Rod (Reactor + Chain Spark): an arc from the hero to the core; every bug near that line is hit
func _bond_rod() -> void:
	var a: Vector2 = soldier_pos
	var c := Vector2(FIELD_W * 0.5, BASE_Y - 34.0)
	var dmg: float = float(_weapon().damage) * damage_mult * 1.5
	for e in enemies:
		if float(e.hp) <= 0.0 or not _can_hurt(e) or e.type == "crate":
			continue
		var p: Vector2 = Vector2(e.pos)
		var k: float = clampf((p - a).dot(c - a) / maxf((c - a).length_squared(), 1.0), 0.0, 1.0)
		if p.distance_to(a + (c - a) * k) > 52.0:
			continue
		e.hp -= dmg
		e.hit_t = HIT_FLINCH_T
		stat_pilot_dmg += dmg
		match _bolt_set:
			"frost":
				e["slow_t"] = maxf(float(e.get("slow_t", 0.0)), 1.5)
				e["slow"] = maxf(float(e.get("slow", 0.0)), 0.3)
			"solar":
				_ignite(e, 1.5, (0.004 if _is_boss(e) else 0.02) * float(e.hp_max))
			"nightmare": e["mark_t"] = maxf(float(e.get("mark_t", 0.0)), 1.5)
		_fx_add("impact", p, 24.0, 0.2, 0.0, 1.6, BOND_GOLD)
	zaps.append({"a": a, "b": c, "life": 0.3, "seed": rng.randf() * 100.0, "col": BOND_GOLD})   # gold: the bond's arc, not a Chain Spark
	_fx_add("nova", c, 28.0, 0.3, 0.0, 2.0, BOND_GOLD)
	_pod_ping("reactor")

# Carrier Strike (Hangar + Drone Barrage): four missiles at the toughest bugs
func _bond_carrier() -> void:
	var targets: Array = enemies.filter(func(e): return float(e.hp) > 0.0 and _can_hurt(e) and e.type != "crate")
	if targets.is_empty():
		return
	targets.sort_custom(func(x, y): return float(x.hp) > float(y.hp))
	var pod := _base_slots.find("hangar")
	var from: Vector2 = Backdrop.pod_pos(maxi(pod, 0), FIELD_W, BASE_Y)
	for k in 4:
		_bc_shot(from, targets[k % targets.size()], float(_weapon().damage) * damage_mult * 3.0, true, true)   # the drone s bonuses once, on the hit (3.0 = the old 2.5 with a plain Hangar)
		_bond_flavour(_shard_q[-1])
		_shard_q[-1]["ttl"] = 2.0
	_fx_add("nova", from, 30.0, 0.35, 0.0, 2.2, BOND_GOLD)   # the launch: a gold ring off the Hangar pod
	_pod_ping("hangar")

# ==== CORE TAP (LONGEVITY-MAP.md: the core-tap merge, Rudy + Luna, 2026-12-04) ====
# ONE TAP, TWO TIMERS (Luna). The hero's ability button bottom left is gone: a tap on the glowing core fires both layers.
# - The hero's move (his ability, _use_ability: _ult_t / _ult_cd with every cut it had) fires whenever ITS timer is ready,
#   from stage 1 as before. It still bursts from the hero.
# - The base layer (the Core Pulse, _use_pulse: wall + stun, Pod 1's extra, the theme bonus) joins the same tap whenever
#   ITS timer is ready, from stage 7 as before. Its extras still roll from the core.
# Where the pulse is off (bounty "no_pulse", the "no_turrets" twist, before stage 7) the tap fires the hero's move alone;
# where the ability is off (bounty "no_ability") it fires the pulse alone. Two rings round the core show the timers, no
# text: inner = the hero's move (his element's colour), outer = the base layer. Everything open is full: the core
# breathes brighter; one full: a steady glow; none full: the core is dimmed.
# The tap: a touch that STARTS on the core, wanders less than CORE_TAP_SLOP and lifts within CORE_TAP_HOLD_MS. A touch
# that began as a drag (steering the hero) never fires it, and the phone's mouse copy of a touch is the same tap
# (the twin; as sheet_drag.gd born_down). AUTO taps the core: with the ability's old logic when his move is ready
# (_update_ability) and with the pulse's old logic when the base layer is (_update_pulse), so either layer that is ready
# joins, as for a person.
const CORE_TAP_R := 38.0          # px from the core's light a touch may start and still be a tap (snug round the core)
const CORE_TAP_SLOP := 14.0       # px a finger may wander before the touch is a drag, never a tap
const CORE_TAP_HOLD_MS := 600     # ms: a press held longer than this is not a tap
const CORE_TAP_TWIN_MS := 250     # ms: a second lift this soon after a tap is the mouse copy of the same touch
const CORE_RING_IN := 17.0        # the hero's ring (inner)
const CORE_RING_OUT := 24.0       # the base's ring (outer)
const CORE_GLOW_R := 46.0         # the glow behind the core when a ring is full
const CORE_GOLD := Color(1.0, 0.82, 0.35)   # the base ring when full (the old pulse's READY gold), and the glow
const CORE_DIM := 0.42            # how dark the veil over the core's light is when nothing is ready
const CORE_POP_T := 0.3           # the hero's ring pops as it fills (as the pulse's _pulse_pop)
# THE THEME BONUS GROWS (decided with the merge): 2 of a theme's buildings fielded = a small taste of its power, 3 = a
# stronger one, 4 = the theme's own power (today's whole-theme power, which replaces Pod 1's extra). The taste rides on top
# of Pod 1's extra; one theme gives it (Base.core_taste_for: the most fielded, then THEME_ORDER). It is the theme's power
# with its strength (wall, stun, shove, missiles, healing, health and coins) times this share. FIRST GUESSES, to be tuned
# in the big balance pass.
const CORE_THEME_K := {2: 0.25, 3: 0.5}
const CORE_STAR_HP := 0.4         # Starfall's taste (Nova Burst cannot half-clear): every bug loses this x the share of its
                                  # health (a boss NOVA_BOSS x the share), divided by NOVA_WAIT_K: the taste fires on the
                                  # plain 70 s wait, Nova only every ~154 s, so per minute the taste stays under the full
                                  # theme at 2 and 3 buildings (review 2026-12-04: undivided, 3 Starfall hurt a boss more
                                  # than 4)
const CORE_HERO_GOLD_SWAP := Color(1.0, 0.55, 0.25)   # the hero's ring when his element is gold-like (Solar): the outer
                                  # ring is the base's gold, so his turns flame orange and the two never read alike
const CORE_GOLD_DIM := 0.4        # the base ring while it charges: CORE_GOLD darkened this much (gold full, dim gold filling)
var _ct := {}                     # the touch on the core now: {"pos", "far", "ms", "idx"} ({} = none)
var _ct_last_ms := -100000        # real time of the last tap (for the twin)
var _ult_pop := 0.0               # seconds of the hero ring's "full" pop left
var _core_taps := 0               # taps that fired something this fight (for tests)
var _core_part_did := 0.0         # what the last theme taste did, as one number (for tests)

func _core_eye() -> Vector2:
	return Backdrop.core_eye(FIELD_W, BASE_Y)

# THE TAP: whatever is ready fires (the hero's move first, so the Reactor's "charge back" lands on a fresh wait)
func _core_tap() -> bool:
	if _preview or paused or picking or game_over or stage_cleared or _outro_t >= 0.0:
		return false
	var fired := false
	if _ability_open() and _ult_t <= 0.0:
		_use_ability()
		fired = true
	if _pulse_open() and _pulse_t <= 0.0:
		_use_pulse()
		fired = true
	if fired:
		_core_taps += 1
	return fired

# read from _input (after its pause / pick guard): a touch that starts on the core and lifts there, nearly still
func _core_input(event: InputEvent) -> void:
	var touch: bool = event is InputEventScreenTouch
	var mouse: bool = event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	if touch or mouse:
		var p: Vector2 = event.position - Vector2(0, _safe_top)
		var idx: int = (event as InputEventScreenTouch).index if touch else 0   # (the phone's mouse copy is finger 0)
		var down: bool = event.pressed
		if down:
			if not _ct.is_empty():
				return   # the twin of the touch already held, or a second finger: one tap at a time
			if p.distance_to(_core_eye()) <= CORE_TAP_R and (_ability_open() or _pulse_open()):
				_ct = {"pos": p, "far": 0.0, "ms": Time.get_ticks_msec(), "idx": idx}
			return
		if _ct.is_empty() or idx != int(_ct.idx):
			return   # a lift of another finger (the one steering), or the twin of a lift already read
		var ct: Dictionary = _ct
		_ct = {}
		if event.is_canceled():
			return   # the phone took the touch (a gesture-bar swipe, the shade, a palm): never a tap (review 2026-12-04)
		var far: float = maxf(float(ct.far), p.distance_to(Vector2(ct.pos)))
		var now: int = Time.get_ticks_msec()
		if far <= CORE_TAP_SLOP and now - int(ct.ms) <= CORE_TAP_HOLD_MS and now - _ct_last_ms >= CORE_TAP_TWIN_MS:
			_ct_last_ms = now
			_core_tap()
		return
	if _ct.is_empty():
		return
	var moved_to := Vector2(-1, -1)
	if event is InputEventScreenDrag and (event as InputEventScreenDrag).index == int(_ct.idx):
		moved_to = (event as InputEventScreenDrag).position
	elif event is InputEventMouseMotion and int(_ct.idx) == 0:
		moved_to = (event as InputEventMouseMotion).position
	if moved_to.x >= 0.0:   # (the farthest it got from where it went down: a touch and its mouse copy are not added up)
		_ct.far = maxf(float(_ct.far), (moved_to - Vector2(0, _safe_top)).distance_to(Vector2(_ct.pos)))

# the hero's ring pops as it fills (called from _update_ability with the wait before this frame)
func _core_hero_pop(was: float, delta: float) -> void:
	if was > 0.0 and _ult_t <= 0.0 and _ability_open() and not Perf.lite():
		_ult_pop = CORE_POP_T
	_ult_pop = maxf(_ult_pop - delta, 0.0)

# the theme whose taste the base layer adds ({} = none): 2 or 3 of it fielded, no whole theme
func _core_part_of() -> Dictionary:
	var on: Array = []
	for id in _base_slots:
		if String(id) != "":
			on.append(String(id))
	return Base.core_taste_for(on)

# called by _pulse_shape (no whole theme): the taste on top of Pod 1's extra
func _core_theme_taste() -> void:
	_core_part_did = 0.0
	var tp := _core_part_of()
	if tp.is_empty():
		return
	var keep: float = _pulse_shaped
	_pulse_shaped = 0.0
	_pulse_theme_fire(String(tp.th), float(CORE_THEME_K.get(int(tp.step), 0.0)))
	_core_part_did = _pulse_shaped
	_pulse_shaped = keep

# Starfall's taste: Nova Burst cannot half-clear the screen, so every bug on it loses a share of its health
func _core_star_taste(k: float) -> float:
	var did := 0.0
	for e in enemies:
		if not _can_hurt(e) or e.type == "crate":
			continue
		var dmg: float = (NOVA_BOSS if _is_boss(e) else CORE_STAR_HP) * k / NOVA_WAIT_K * float(e.hp_max)
		e.hp -= dmg
		e.hit_t = HIT_FLINCH_T
		_count_dmg("base", dmg, e)
		did += 1.0
	_fx_add("nova", soldier_pos, 150.0, 0.6, 0.0, 4.5 * k, NOVA_COL)   # Nova Burst's white-gold ring, smaller
	return did

# THE TWO RINGS round the core (drawn in _draw_pulse, under the wall): inner = the hero's move, outer = the base layer
func _draw_core_rings() -> void:
	var hero_on := _ability_open()
	var base_on := _pulse_open()
	if not hero_on and not base_on:
		return
	var eye := _core_eye()
	var hcol: Color = _core_hero_col()
	var bcol: Color = CORE_GOLD.darkened(CORE_GOLD_DIM)   # the base ring has a colour of its own, never the building's
	var h_full: bool = hero_on and _ult_t <= 0.0
	var b_full: bool = base_on and _pulse_t <= 0.0
	# both layers open and both full: the core breathes brighter. With one layer open (before stage 7, no pulse, no
	# ability) a full ring is the steady glow in ITS colour, so gold always means "the base is ready" (review 2026-12-04)
	var all_full: bool = hero_on and base_on and h_full and b_full
	var beat: float = 0.5 + 0.5 * sin(time_alive * 4.0)
	if all_full:
		Backdrop.soft_glow(self, eye, CORE_GLOW_R * (1.0 + 0.2 * beat), Color(CORE_GOLD.lerp(Color.WHITE, 0.25), 0.75 + 0.25 * beat))
	elif h_full or b_full:   # one full: a steady glow in its colour (the hero's element; the base's gold)
		Backdrop.soft_glow(self, eye, CORE_GLOW_R * 0.8, Color(hcol if h_full else CORE_GOLD, 0.55))
	else:   # none: the core's light dimmed
		Backdrop.dot(self, eye, CORE_RING_IN - 2.0, Color(0.02, 0.04, 0.08, CORE_DIM))
	# whose base layer it is: its picture in the middle (a whole theme's sign, or Pod 1's building), as on the old pulse
	var mid: Texture2D = null
	if base_on:
		if _pulse_theme != "":
			mid = _tex.get("theme_pic")
		elif _pulse_kind != "":
			mid = _tex.get("bld_" + _pulse_kind)
	if mid != null:
		Backdrop.dot(self, eye, 12.0, Color(0.03, 0.06, 0.12, 0.72))
		draw_texture_rect(mid, Rect2(eye - Vector2(10, 10), Vector2(20, 20)), false, Color(1, 1, 1, 1.0 if b_full else 0.55))
	var breath: float = beat if all_full else 0.0
	if hero_on:
		_core_ring(eye, CORE_RING_IN, hcol, 1.0 - _ult_t / maxf(_ult_cd, 1.0), h_full, _ult_pop / CORE_POP_T, breath)
	if base_on:
		_core_ring(eye, CORE_RING_OUT, CORE_GOLD if b_full else bcol, 1.0 - _pulse_t / maxf(_pulse_wait(), 1.0), b_full, _pulse_pop / 0.3, breath)
	if _ult_flash > 0.0:   # he fired: a ring in his colour breaks off the inner ring (the pulse's own wave is _pulse_flash)
		draw_arc(eye, CORE_RING_IN + 46.0 * (1.0 - pow(_ult_flash, 3.0)), 0.0, TAU, 48, Color(hcol, _ult_flash), 3.0, true)

# the hero's ring colour: his element's, unless it is gold-like (Solar), which is the base ring's colour
func _core_hero_col() -> Color:
	var hcol: Color = Heroes.element_color(Heroes.element_of(_hero_id))
	var d := Vector3(hcol.r - CORE_GOLD.r, hcol.g - CORE_GOLD.g, hcol.b - CORE_GOLD.b)
	return CORE_HERO_GOLD_SWAP if d.length() < 0.25 else hcol

# one ring: a faint track that fills clockwise from the top, bright and whole when full (pop = 1..0 of its "full" pop)
func _core_ring(c: Vector2, r: float, col: Color, k: float, full: bool, pop: float, breath: float) -> void:
	if not full:
		draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.12), 2.0, true)
		draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * clampf(k, 0.0, 1.0), 48, Color(col, 0.85), 2.5, true)
		return
	var pk: float = 1.0 - clampf(pop, 0.0, 1.0)   # 0..1 through the pop (1 = none running)
	var sc: float = 1.0 + 0.25 * sin(PI * pk) if pop > 0.0 else 1.0
	draw_arc(c, (r + 1.5 * breath) * sc, 0.0, TAU, 48, Color(col.lerp(Color.WHITE, 0.3), 0.8 + 0.2 * breath), 3.0, true)
	if pop > 0.0:   # ... and a soft ring breaks off it
		draw_arc(c, r + 30.0 * (1.0 - pow(1.0 - pk, 3.0)), 0.0, TAU, 48, Color(col, 0.6 * (1.0 - pk)), 2.0, true)

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_core|state"): none / hero / base / both = which rings are full;
# tap = both full and a crowd near the base, then the tap fires both
func _dbg_core(state: String = "both") -> void:
	wave_spawn_t = 999.0
	_ult_t = 0.0 if state in ["hero", "both", "tap"] else _ult_cd * 0.45
	_pulse_t = 0.0 if state in ["base", "both", "tap"] else _pulse_wait() * 0.6
	if state == "tap":
		for i in 7:
			_spawn("scout", Vector2(FIELD_W * (0.12 + 0.76 * float(i) / 6.0), BASE_Y - 160.0 - 30.0 * float(i % 3)))
		get_tree().create_timer(0.6).timeout.connect(func(): _core_tap())
# ==== END CORE TAP ====

# ------------------------------------------------------------------ CORE PULSE (2026-11-10)
# The base's own button (Rudy: "the base as a whole, one can act like a shield"). Tap the core:
# for PULSE_T seconds nothing can hurt the base, every bug close to it is stunned and takes a
# knock, enemy shots in the air are wiped, and a little shield comes back. Then it recharges for
# PULSE_CD seconds (the ring round the core fills). Opens after stage PULSE_FROM. AUTO presses it
# when the shield is low and a crowd is in. The base still never shoots: this is a wall, not a gun.
const PULSE_FROM := Base.PULSE_FROM
const PULSE_T := 4.0
const PULSE_CD := 70.0
const PULSE_REACH := 300.0     # bugs this far above the base line or closer are caught
var _pulse_t := 20.0           # seconds until it is ready
var _pulse_live := 0.0         # seconds of the wall left
var _pulse_flash := 0.0
var _pulse_blocked := 0        # hits it stopped this fight (shown on nothing yet; for the sim)
# SHAPED BY SLOT 1 (2026-11-18, Base.PULSE): the building on the first slot adds one thing to the pulse.
# First guesses, not balanced.
const PULSE_WALL_ADD := 1.5    # shield_gen: the wall stands this much longer
const PULSE_MEND := 0.08       # repair_bay: share of the hull back (of the shield when the hull is whole)
const PULSE_DMG := 1.25        # armory: the hero's shots for PULSE_DMG_T seconds
const PULSE_DMG_T := 5.0
const PULSE_HEAL := 0.12       # medbay: share of the hero's health back
const PULSE_SHOVE := 60.0      # plating: px a caught bug is thrown back up
const PULSE_DRONE_RATE := 2.0  # hangar: the gun drone's fire rate for PULSE_DRONE_T seconds
const PULSE_DRONE_T := 6.0
const PULSE_CHARGE := 0.25     # reactor: share of the hero ability's cooldown given at once
const PULSE_MARK_T := 6.0      # radar: caught bugs are marked (every hit crits)
const PULSE_COINS := 0.5       # refinery: share of its coins a caught bug drops at once
var _pulse_kind := ""          # the building on slot 1 ("" = a plain pulse); set in _apply_base
var _pulse_dmg_t := 0.0        # seconds of the Armory's boost left (damage_mult carries it meanwhile)
var _pulse_drone_t := 0.0      # seconds of the Hangar's scramble left
var _pulse_shaped := 0.0       # what the last shaped pulse did, as one number (bugs, seconds, HP...; for tests)
# A WHOLE THEME'S POWER (2026-12-02, Base.THEMES "pulse"): with all four of a theme on the base the pulse
# does this in place of slot 1's shape. First guesses, to be tuned.
var _pulse_theme := ""         # the theme whose power the pulse is ("" = none); set in _apply_base
const TP_BASTION_SHOVE := 150.0   # Fortress, Bastion Burst: every bug on screen thrown this far back up...
const TP_BASTION_STUN := 2.5      # ...and stunned this long; the wall stands TP_BASTION_WALL longer
const TP_BASTION_WALL := 1.0
const TP_MISSILES := 12           # War Machine, Missile Barrage: missiles, spread over the toughest bugs
const TP_MISSILE_HP := 0.3        # a missile takes this share of a bug's full health...
const TP_MISSILE_BOSS := 0.02     # ...of a boss's
const TP_HEAL := 0.20             # Lifeline Surge: share of the hero's health back, the same of the shield...
const TP_HULL := 0.08             # ...and this of the hull
const TP_GOLD_HP := 0.25          # Prospector, Gold Rush: every bug on screen loses this share of its health
const TP_GOLD_COINS := 1.0        # ...and drops this share of its coins at once
# NOVA BURST (2026-12-02, Rudy: no longer a power card, no button of its own): it is the power of the
# STARFALL theme (Base.THEMES): field all four of its buildings and the Core Pulse becomes Nova Burst. It
# clears every bug on screen (as the card did; a boss takes NOVA_BOSS of her health instead) and then waits
# NOVA_WAIT_K times as long as any other pulse.
const NOVA_WAIT_K := 2.2          # the pulse waits 70 s; Nova Burst about 154 s
const NOVA_BOSS := 0.15
const NOVA_COL := Color(1.0, 0.9, 0.6)
var _nova_did := 0.0              # bugs the last one cleared (for tests)

func _pulse_col() -> Color:
	if _pulse_theme != "":
		return Base.theme_col(_pulse_theme)
	return Color(Base.BUILDINGS[_pulse_kind].col) if _pulse_kind != "" else Color(0.31, 0.88, 1.0)

# the extra of the building on slot 1, on top of the plain pulse; `caught` = the non-boss bugs it stunned
# (a whole theme takes its place)
func _pulse_shape(caught: Array) -> void:
	_pulse_shaped = 0.0
	if _pulse_theme != "":
		_pulse_theme_fire()
		return
	_core_theme_taste()   # CORE TAP: 2 or 3 of a theme add a taste of its power, on top of Pod 1's extra
	if _pulse_kind == "":
		return
	var col := _pulse_col()
	match _pulse_kind:
		"shield_gen":
			_pulse_live += PULSE_WALL_ADD
			_pulse_shaped = _pulse_live
		"repair_bay":
			if hull < hull_max:
				_pulse_shaped = minf(hull_max * PULSE_MEND, hull_max - hull)
				hull += _pulse_shaped
			else:
				_pulse_shaped = minf(shield_max * PULSE_MEND, shield_max - shield)
				shield += _pulse_shaped
		"armory":
			if _pulse_dmg_t <= 0.0:
				damage_mult *= PULSE_DMG
			_pulse_dmg_t = PULSE_DMG_T
			_pulse_shaped = damage_mult
			_fx_add("nova", soldier_pos, 70.0, 0.4, 0.0, 2.0, col)
		"medbay":
			_pulse_shaped = minf(roundf(pilot_hp_max * PULSE_HEAL), pilot_hp_max - pilot_hp)
			pilot_hp += _pulse_shaped
			_fx_add("nova", soldier_pos, 70.0, 0.4, 0.0, 2.0, col)
			if _pulse_shaped > 0.0:
				_float_text(soldier_pos + Vector2(0, -60), "+%d" % int(_pulse_shaped), col)
		"plating":
			for e in caught:
				if e.has("pick_at"):   # a picker sitting on the shield is knocked off it too (else _pick_step put it straight back: night round 5)
					e.erase("pick_at")
					e.erase("picker")
				e.pos = Vector2(e.pos) + Vector2(0.0, -PULSE_SHOVE)
				_pulse_shaped += 1.0
		"hangar":
			_pulse_drone_t = PULSE_DRONE_T
			_pulse_shaped = PULSE_DRONE_T
			if _drone_on:
				_fx_add("nova", _drone_pos(), 50.0, 0.4, 0.0, 2.0, col)
		"reactor":
			_pulse_shaped = minf(_ult_cd * PULSE_CHARGE, _ult_t)
			_ult_t -= _pulse_shaped
			_fx_add("nova", soldier_pos, 70.0, 0.4, 0.0, 2.0, col)
		"radar":
			for e in caught:
				if e.type != "crate":
					e["mark_t"] = maxf(float(e.get("mark_t", 0.0)), PULSE_MARK_T)
					_pulse_shaped += 1.0
		"refinery":
			for e in caught:
				var c: float = float(Dictionary(StageData.ENEMIES[e.type]).get("coins", 0.0)) * PULSE_COINS
				if c <= 0.0 or e.type == "crate":
					continue
				gems.append({"pos": Vector2(e.pos), "tier": 0, "coin": true, "life": 16.0, "value": c * _streak_mult(),
					"vel": Vector2(rng.randf_range(-45, 45), rng.randf_range(-75, -30))})
				_pulse_shaped += c
	_pod_ping(_pulse_kind)

# the whole theme's power (Base.THEMES "pulse"); _pulse_shaped = what it did, for tests
# (CORE TAP 2026-12-04: `which` + `power_k` fire a TASTE of a theme fielded 2 or 3 strong, power_k = CORE_THEME_K)
func _pulse_theme_fire(which: String = "", power_k: float = 1.0) -> void:
	var th: String = which if which != "" else _pulse_theme
	var col: Color = Base.theme_col(th) if which != "" else _pulse_col()
	var eye := Backdrop.core_eye(FIELD_W, BASE_Y)
	match th:
		"fortress":   # Bastion Burst: the whole screen is shoved back and stunned, the wall stands longer
			_pulse_live += TP_BASTION_WALL * power_k
			for e in enemies:
				if not _can_hurt(e) or e.type == "crate":
					continue
				if _is_boss(e):
					e.slow = 0.4
					e.slow_t = TP_BASTION_STUN * power_k
					continue
				if e.has("pick_at"):   # a picker sitting on the shield is knocked off it (else _pick_step puts it straight back)
					e.erase("pick_at")
					e.erase("picker")
				e.pos = Vector2(e.pos) + Vector2(0.0, -TP_BASTION_SHOVE * power_k)
				e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), TP_BASTION_STUN * power_k)
				_pulse_shaped += 1.0
			if _fx7_pic("bastion_wave") != null:   # Luna s steel arc rises off the core (job 7)
				_fx7_live.append({"kind": "bastion", "born": time_alive})
			else:
				_fx_add("nova", eye, 520.0, 0.8, 0.0, 3.0, col)
		"war_machine":   # Missile Barrage: missiles spread over the toughest bugs on screen
			var tg: Array = []
			for e in enemies:
				if _can_hurt(e) and e.type != "crate" and float(e.hp) > 0.0:
					tg.append(e)
			tg.sort_custom(func(x, y): return float(x.hp) > float(y.hp))
			if tg.is_empty():
				return
			var idx := 0
			var landed: Array[int] = []   # missiles sent to each bug of tg (only its first two burst)
			landed.resize(tg.size())
			landed.fill(0)
			for k in roundi(TP_MISSILES * power_k):   # round the list; a bug already finished is skipped (no overkill)
				var e: Dictionary = {}
				for s in tg.size():
					var cand: Dictionary = tg[(idx + s) % tg.size()]
					if float(cand.hp) > 0.0:
						e = cand
						landed[(idx + s) % tg.size()] += 1
						idx = (idx + s + 1) % tg.size()
						break
				if e.is_empty():
					break
				var dmg: float = minf(float(e.hp_max) * (TP_MISSILE_BOSS if _is_boss(e) else TP_MISSILE_HP), float(e.hp))
				e.hp -= dmg
				e.hit_t = HIT_FLINCH_T
				_count_dmg("base", dmg, e)
				_pulse_shaped += dmg
				if _fx7_pic("missile") != null:   # Luna s missiles fly from the core and burst on their bugs (job 7)
					_fx7_missile(k, e, landed[(idx - 1 + tg.size()) % tg.size()] <= 2)
				elif k < 8:   # a blast on each of the first few (the rest land on the same bugs)
					_fx_add("nova", Vector2(e.pos), 46.0, 0.35, 0.0, 1.8, col)
			_burst(eye + Vector2(0, -30), 40.0, col, 12)
		"lifeline":   # Lifeline Surge: the hero, the shield and the hull mend at once
			var hp_back: float = minf(roundf(pilot_hp_max * TP_HEAL * power_k), pilot_hp_max - pilot_hp)
			pilot_hp += hp_back
			var sh_back: float = minf(shield_max * TP_HEAL * power_k, shield_max - shield)
			shield += sh_back
			var hu_back: float = minf(hull_max * TP_HULL * power_k, hull_max - hull)
			hull += hu_back
			_pulse_shaped = hp_back + sh_back + hu_back
			_fx7_add("lifeline_wave", soldier_pos, 90.0, 0.5, 2.2, col, 1.0 / FX7_WAVE_RING)   # Luna s green ring (job 7), else the old ring
			_fx7_add("lifeline_wave", eye, 300.0, 0.6, 2.4, col, 1.0 / FX7_WAVE_RING)
		"starfall":   # Nova Burst: every bug on screen is gone, a boss takes a big hit
			if power_k < 1.0:
				_pulse_shaped = _core_star_taste(power_k)   # (CORE TAP: a taste hurts every bug instead of clearing them)
			else:
				_nova_clear()
				_pulse_shaped = _nova_did
		"prospector":   # Gold Rush: every bug on screen is hurt and drops its coins
			for e in enemies:
				if not _can_hurt(e) or e.type == "crate":
					continue
				if not _is_boss(e):
					var dmg: float = TP_GOLD_HP * power_k * float(e.hp_max)
					e.hp -= dmg
					e.hit_t = HIT_FLINCH_T
					_count_dmg("base", dmg, e)
				var c: float = float(Dictionary(StageData.ENEMIES[e.type]).get("coins", 0.0)) * TP_GOLD_COINS * power_k
				if c > 0.0 and not _is_boss(e):
					gems.append({"pos": Vector2(e.pos), "tier": 0, "coin": true, "life": 16.0, "value": c * _streak_mult(),
						"vel": Vector2(rng.randf_range(-45, 45), rng.randf_range(-75, -30))})
					_pulse_shaped += c
			_fx7_add("gold_burst", eye, 520.0, 0.8, 3.0, col, 0.55, 2.0)   # Luna s ring of gold glints (job 7; about 290 px growing to 570, not the old ring s 520 to 1560: her glints blurred into blobs that big), else the old ring
	for id in Array(Dictionary(Base.THEMES.get(th, {})).get("bld", [])):
		_pod_ping(String(id))

# NOVA BURST (it was a one-use power card): every bug on screen dies, as the card's did; a boss takes
# NOVA_BOSS of her health instead
func _nova_clear() -> void:
	_nova_did = 0.0
	for e in enemies.duplicate():
		if not _can_hurt(e):
			continue
		if _is_boss(e):
			var dmg: float = NOVA_BOSS * float(e.hp_max)
			e.hp -= dmg
			e.hit_t = HIT_FLINCH_T
			_count_dmg("base", dmg, e)
			continue
		if e.type == "crate":
			continue
		e.hp = 0.0
		_kill(e)
		_nova_did += 1.0
	enemies = enemies.filter(func(e): return float(e.hp) > 0.0 or e.type == "crate" or _is_boss(e))
	_burst(soldier_pos, 60.0, NOVA_COL, 24)
	_fx_add("nova", soldier_pos, 150.0, 0.7, 0.0, 4.5)   # Luna's white-gold ring sweeps the screen
	var star := _fx7_pic("nova_star")
	if star != null:   # ...and her four-point star flares over him as it goes (job 7)
		if not _fx_tex.has("fx7_nova_star"):
			_fx_tex["fx7_nova_star"] = star
		_fx_add("fx7_nova_star", soldier_pos, 300.0, 0.7, 0.0, 1.5)
	shake = maxf(shake, 0.6)

func _pulse_open() -> bool:
	return (stage_unlocked > PULSE_FROM or DevTools.on) and not _mods.has("no_turrets") and bounty != "no_pulse"

func _pulse_wait() -> float:
	return PULSE_CD * _pulse_cd_mult * (NOVA_WAIT_K if _pulse_theme == "starfall" else 1.0)

func _pulse_setup() -> void:
	if _preview:
		return
	_pulse_t = 20.0
	_pulse_live = 0.0
	_pulse_flash = 0.0
	_pulse_blocked = 0
	_pulse_dmg_t = 0.0     # (damage_mult was worked out afresh just before: nothing to give back)
	_pulse_drone_t = 0.0
	# (its own invisible button over the core stood here: since the CORE TAP merge the tap is read in _core_input)

func _use_pulse() -> void:
	if not _pulse_open():
		_float_text(Backdrop.core_eye(FIELD_W, BASE_Y) + Vector2(0, -54), "Unlocks after stage %d" % PULSE_FROM, Color(0.75, 0.82, 0.92))
		return
	if _pulse_t > 0.0 or paused or picking or game_over or stage_cleared or _outro_t >= 0.0:
		return
	_pulse_t = _pulse_wait()
	_pulse_live = PULSE_T + _pulse_bonus + _evo_pulse
	_pulse_flash = 1.0
	_buzz(55)
	_ai_pulse = 1.0
	var eye := Backdrop.core_eye(FIELD_W, BASE_Y)
	pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	_fx_add("nova", eye, 320.0, 0.7, 0.0, 2.6, _pulse_col())
	shake = maxf(shake, 0.5)
	hitstop = maxf(hitstop, 0.08)
	Sfx.play("pulse")
	var caught: Array = []
	for e in enemies:
		if e.pos.y < BASE_Y - PULSE_REACH or not _can_hurt(e):
			continue
		if _is_boss(e):
			e.slow = 0.4
			e.slow_t = 2.5
		else:
			e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 2.0)
			var dmg: float = 0.15 * float(e.hp_max)
			e.hp -= dmg
			e.hit_t = HIT_FLINCH_T
			_count_dmg("base", dmg, e)
			caught.append(e)
	for b in enemy_bullets:   # ENEMY STYLES: a rivet of a burst swept away spends its burst (_burst_gone)
		if b.pos.y >= BASE_Y - PULSE_REACH:
			_burst_gone(b)
	enemy_bullets = enemy_bullets.filter(func(b): return b.pos.y < BASE_Y - PULSE_REACH)
	if shield < shield_max:
		shield = minf(shield + shield_max * 0.05, shield_max)
	_pulse_shape(caught)
	_ks_stasis()   # the Research Tree: Stasis Pulse
	for i in Base.SLOTS:
		_pod_ping_t[i] = time_alive

var _mx := MotionFx.new()      # Luna s motion extras: sparks, ripples, shards, bursts (motion_fx.gd)
var _evo_fly := false            # an evolution card is flying into him: its landing (_cards_leave) fires the evolve burst
var _pulse_pop := 0.0           # the moment the charge turns READY: a 0.3 s pop of the gold ring (motion pass)
var _ai_pulse := 1.0
func _update_pulse(delta: float) -> void:
	var was_t: float = _pulse_t
	_pulse_t = maxf(_pulse_t - delta, 0.0)
	if was_t > 0.0 and _pulse_t <= 0.0 and not Perf.lite():
		_pulse_pop = 0.3
		_mx.flare()   # Luna s twinkle on the core
	_pulse_pop = maxf(_pulse_pop - delta, 0.0)
	_fx7_step()   # Luna s job-7 moments that are done
	_pulse_live = maxf(_pulse_live - delta, 0.0)
	_pulse_flash = maxf(_pulse_flash - delta * 1.6, 0.0)
	_pulse_drone_t = maxf(_pulse_drone_t - delta, 0.0)
	if _pulse_dmg_t > 0.0:
		_pulse_dmg_t -= delta
		if _pulse_dmg_t <= 0.0:
			damage_mult /= PULSE_DMG   # the Armory's boost runs out
	# AUTO: the shield is low and a crowd is close, a second late; then it taps the core (CORE TAP: his move joins if ready)
	if auto_on and not dragging and _pulse_t <= 0.0 and _pulse_open() and shield < shield_max * 0.6:
		var near := 0
		for e in enemies:
			near += 1 if e.pos.y > BASE_Y - PULSE_REACH else 0
		if near >= 4:
			_ai_pulse -= delta
			if _ai_pulse <= 0.0:
				if _preview:
					_use_pulse()   # (the Try window: as before the merge)
				else:
					_core_tap()
		else:
			_ai_pulse = 1.0

# over the core: the two rings (CORE TAP, _draw_core_rings), and the wall itself while it stands
func _draw_pulse() -> void:
	if _preview:
		return
	_draw_core_rings()   # CORE TAP: the hero's ring, the base's ring, the glow, the picture in the middle
	if not _pulse_open():
		return
	var eye := Backdrop.core_eye(FIELD_W, BASE_Y)
	var cyan := _pulse_col().lerp(Color(0.31, 0.88, 1.0), 0.25)   # toward the colour of the building on slot 1
	if _pulse_dmg_t > 0.0 or _pulse_drone_t > 0.0:   # a boost is running: a thin arc round the hero / the drone
		var bp: Vector2 = soldier_pos if _pulse_dmg_t > 0.0 else (_drone_pos() if _drone_on else eye)
		var bk: float = (_pulse_dmg_t / PULSE_DMG_T) if _pulse_dmg_t > 0.0 else _pulse_drone_t / PULSE_DRONE_T
		draw_arc(bp, 30.0 if _pulse_dmg_t > 0.0 else 20.0, -PI / 2.0, -PI / 2.0 + TAU * bk, 40, Color(cyan, 0.8), 2.0, true)
	if _pulse_live > 0.0:
		var k := minf(_pulse_live / PULSE_T, 1.0)
		var fade: float = clampf(_pulse_live / 0.3, 0.0, 1.0)   # the wall fades over its last 0.3 s (it used to snap off)
		var c := Vector2(FIELD_W * 0.5, BASE_Y)
		var pts := Backdrop._ell_pts(c, DOME_RX + 4.0, DOME_RY + 4.0, PI, TAU)
		draw_polyline(pts, Color(1, 1, 1, (0.35 + 0.4 * k) * fade), 5.0, true)
		draw_polyline(pts, Color(cyan, 0.9 * fade), 2.0, true)
		if _p2.has("dome_shell"):   # the wall while the pulse holds: Luna s shell lit up bright over the dome
			draw_texture_rect(_p2["dome_shell"], Rect2(c.x - DOME_RX - 4.0, c.y - DOME_RY - 4.0, DOME_RX * 2.0 + 8.0, DOME_RY + 4.0), false, Color(cyan.lerp(Color.WHITE, 0.5), (0.55 + 0.25 * sin(time_alive * 12.0)) * fade))
		else:
			draw_colored_polygon(Backdrop._ell_pts(c, DOME_RX, DOME_RY, PI, TAU), Color(cyan, (0.06 + 0.06 * sin(time_alive * 12.0)) * fade))
	if _pulse_flash > 0.0 and _fx7_pic("pulse_wave") == null:   # (with Luna s wave picture it is drawn as light: _draw_fx7)
		draw_arc(eye, 21.0 + 150.0 * (1.0 - pow(_pulse_flash, 3.0)), 0.0, TAU, 64, Color(cyan, _pulse_flash), 3.0, true)   # eased out: fast off the core, slowing as it spreads

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_pulse"): the Core Pulse fires now
func _dbg_pulse() -> void:
	_pulse_t = 0.0
	_use_pulse()

# RESEARCH (Research.bonus): the lab's finished levels, on top of everything else
func _apply_research(sv: Dictionary) -> void:
	var rb := Research.bonus(sv)
	shield_max *= 1.0 + float(rb.shield)
	shield = shield_max
	hull_max *= 1.0 + float(rb.hull)
	hull = hull_max
	damage_mult *= 1.0 + float(rb.damage)
	pilot_hp_max = roundf(pilot_hp_max * (1.0 + float(rb.hp)))
	pilot_hp = pilot_hp_max
	_crit_rate += float(rb.crit)
	_drone_mult *= 1.0 + float(rb.drone)
	_ult_cd /= 1.0 + float(rb.ability)
	_ult_cd = maxf(_ult_cd, _ult_cd_pre_base * ABILITY_FLOOR)   # the Reactor, its themes and the lab together never cut more than half
	_coin_mult *= 1.0 + float(rb.coins)
	# THE RESEARCH TREE'S NEW KINDS AND KEYSTONES (RESEARCH-TREE-PLAN.md section 3; built 2026-12-04, NOT MEASURED YET:
	# the plan's numbers as written; balance_sim with each one on and off is the plan's step 7)
	_lab_pierce = clampf(float(rb.pierce), 0.0, 0.5)
	_lab_drone_rate = 1.0 + float(rb.drone_rate)
	_pulse_cd_mult /= 1.0 + float(rb.pulse)   # "charges 10% faster": the wait divided, as the ability's
	_lab_crit = float(rb.crit)
	_ks = {}
	if not _preview:
		for k in Research.keys(sv):
			_ks[String(k)] = true
	_ks_reset()

# ---- THE RESEARCH TREE IN THE FIGHT (keystones; each has its cap from the plan)
const KS_ARC_SHARE := 0.25        # Crit Arc: the jump hits for this share of the crit ...
const KS_ARC_REACH := 160.0       # ... on the nearest other bug this close
const KS_HOT_AFTER := 3.0         # Hot Barrel: firing this long without a break ...
const KS_HOT_GAP := 0.6           # ... (a pause longer than this is a break) ...
const KS_HOT_DMG := 1.08          # ... hits this much harder
const KS_SPIKE_SHARE := 0.3       # Spiked Dome: a jolt = this share of one hero shot
const KS_SPIKE_PER_S := 4.0       # at most this many jolts a second
const KS_STAND_AT := 0.25         # Last Stand: the hull under this share ...
const KS_STAND_FILL := 0.2        # ... refills the shield by this share, once a fight
const KS_OVERCLOCK_T := 4.0       # Overclock: the drone fires twice as fast this long after the ability
const KS_SPOT_DMG := 1.10         # Spotter Drone: the hero's hits on the marked bug
const KS_WATCH_DMG := 1.10        # Overwatch: the hero's hits on bugs close to the shield ...
const KS_WATCH_NEAR := 140.0      # ... (this far above the dome's top)
const KS_STASIS_SLOW := 0.2       # Stasis Pulse: the pulse's bugs slowed this much ...
const KS_STASIS_T := 2.0          # ... this long (after the pulse's own freeze)
var _lab_pierce := 0.0
var _lab_drone_rate := 1.0
var _lab_crit := 0.0              # the Lab's own crit rate (Wingman Link's drone crits with this only)
var _ks := {}                     # keystone id -> true
var _ks_fire_t := -99.0           # Hot Barrel: when the hero last fired, and since when he fires without a break
var _ks_fire_from := -99.0
var _ks_pace := 0.0               # the wait between his volleys as _aim_and_fire last worked it out (after cards, AUTO, bursts, ability)
var _ks_spikes := 0.0             # Spiked Dome: jolts left (refills KS_SPIKE_PER_S a second)
var _ks_stand_used := false
var _ks_overclock := 0.0
var _ks_spot_id := -1             # Spotter Drone: the marked bug
var _ks_spot_look := 0.0
var _ks_last_hit := -1            # Wingman Link: the bug the hero hit last

func _ks_reset() -> void:
	_ks_fire_t = -99.0
	_ks_fire_from = -99.0
	_ks_spikes = KS_SPIKE_PER_S
	_ks_stand_used = false
	_ks_overclock = 0.0
	_ks_spot_id = -1
	_ks_spot_look = 0.0
	_ks_last_hit = -1

func _ks_on(id: String) -> bool:
	return _ks.has(id)

# every frame (beside _update_drone)
func _ks_tick(delta: float) -> void:
	if _ks.is_empty():
		return
	_ks_spikes = minf(_ks_spikes + delta * KS_SPIKE_PER_S, KS_SPIKE_PER_S)
	_ks_overclock = maxf(_ks_overclock - delta, 0.0)
	if _ks_on("C-b") and _drone_on:
		_ks_spot_look -= delta
		if _ks_spot_look <= 0.0:   # the biggest bug on screen, looked for twice a second
			_ks_spot_look = 0.5
			var big := -1.0
			_ks_spot_id = -1
			for e in enemies:
				if float(e.pos.y) > 40.0 and e.type != "crate" and float(e.hp) > 0.0 and float(e.hp_max) > big:
					big = float(e.hp_max)
					_ks_spot_id = int(e.id)

# Hot Barrel: called on every volley the hero fires; the damage factor for it
func _ks_hot() -> float:
	if not _ks_on("A-b"):
		return 1.0
	# A BREAK IS MEASURED AGAINST HIS OWN PACE (review of the tree): a fixed 0.6 s made every round of Orbit's sniper
	# (one a second, held up to 0.45 s for a target) and of a heavy gun on AUTO a new start, so it never switched on
	if time_alive - _ks_fire_t > maxf(KS_HOT_GAP, _ks_pace * 1.5 + 0.1):
		_ks_fire_from = time_alive
	_ks_fire_t = time_alive
	return KS_HOT_DMG if time_alive - _ks_fire_from >= KS_HOT_AFTER else 1.0

# the hero's own hit on bug e: Overwatch and Spotter Drone
func _ks_hero_hit(e: Dictionary) -> float:
	if _ks.is_empty():
		return 1.0
	var m := 1.0
	if _ks_on("K1") and float(e.pos.y) > BASE_Y - DOME_RY - KS_WATCH_NEAR:
		m *= KS_WATCH_DMG
	if _ks_on("C-b") and int(e.id) == _ks_spot_id:
		m *= KS_SPOT_DMG
	return m

# after the hero's hit on e landed: Crit Arc's one jump, Wingman Link's target
func _ks_after_hit(b: Dictionary, e: Dictionary, dmg: float) -> void:
	_ks_last_hit = int(e.id)
	if not _ks_on("A-a") or not bool(b.get("lucky", false)) or bool(b.get("arced", false)) or dmg <= 0.0:
		return
	b["arced"] = true   # one jump a shot (it never starts Chain Spark's chains: _chain is not called)
	var best := {}
	var bd := KS_ARC_REACH
	for o in enemies:
		if int(o.id) == int(e.id) or float(o.hp) <= 0.0 or o.type == "crate" or not _can_hurt(o):
			continue
		var dd: float = Vector2(o.pos).distance_to(e.pos)
		if dd < bd:
			bd = dd
			best = o
	if best.is_empty():
		return
	var jd: float = dmg * KS_ARC_SHARE
	best.hp -= jd
	best.hit_t = HIT_FLINCH_T
	stat_pilot_dmg += jd
	_count_dmg("hero", jd, best)
	_show_dmg(best, jd, false, 1.0)
	_drone_beam = {"a": Vector2(e.pos), "b": Vector2(best.pos), "life": 0.12, "col": Color(1.0, 0.85, 0.4)}

# Spiked Dome: bug e touched the shield (a peck; or a crash, and then the jolt goes to the nearest bug beside it)
func _ks_spike(e: Dictionary, crashed: bool) -> void:
	if not _ks_on("B-a") or shield <= 0.0 or _ks_spikes < 1.0:
		return
	var tgt: Dictionary = e
	if crashed:
		tgt = {}
		var bd := 80.0
		for o in enemies:
			if is_same(o, e) or float(o.hp) <= 0.0 or o.type == "crate" or not _can_hurt(o):
				continue
			var dd: float = Vector2(o.pos).distance_to(e.pos)
			if dd < bd:
				bd = dd
				tgt = o
		if tgt.is_empty():
			return
	elif not _can_hurt(tgt):
		return
	_ks_spikes -= 1.0
	var jd: float = float(_weapon().damage) * damage_mult * KS_SPIKE_SHARE
	tgt.hp -= jd
	tgt.hit_t = HIT_FLINCH_T
	stat_pilot_dmg += jd
	_count_dmg("base", jd, tgt)
	_burst(Vector2(tgt.pos), 6.0, Color(0.6, 0.95, 1.0), 4)

# Last Stand: once a fight, the hull under a quarter refills the shield by a fifth (a chosen heal)
func _ks_stand() -> void:
	if _ks_on("B-b") and not _ks_stand_used and hull > 0.0 and hull < hull_max * KS_STAND_AT:
		_ks_stand_used = true
		shield = minf(shield + shield_max * KS_STAND_FILL, shield_max)
		_mx.ripple(Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY * 0.6), MotionFx.shield_col(elite, _theme_col))

# Stasis Pulse: the bugs the pulse hit (with Starfall's Nova Burst: the bugs left) are slowed after its freeze. The
# slow is taken with max() against any other; a boss keeps the longer of its two slows, never both.
func _ks_stasis() -> void:
	if not _ks_on("K2"):
		return
	var all_left: bool = _pulse_theme == "starfall"
	for e in enemies:
		if float(e.hp) <= 0.0 or e.type == "crate" or not _can_hurt(e):
			continue
		if not all_left and float(e.pos.y) < BASE_Y - PULSE_REACH:
			continue
		if _is_boss(e):
			if float(e.get("slow_t", 0.0)) < KS_STASIS_T:
				e.slow_t = KS_STASIS_T
				e.slow = maxf(float(e.get("slow", 0.0)), KS_STASIS_SLOW)
			continue
		e.slow_t = maxf(float(e.get("slow_t", 0.0)), float(e.get("freeze_t", 0.0)) + KS_STASIS_T)
		e.slow = maxf(float(e.get("slow", 0.0)), KS_STASIS_SLOW)

# ---- SETTINGS read at the stage start (settings.gd): the buzz, the shake, the numbers, auto-advance
var _haptics := true
var _shake_mult := 1.0
var _dmg_numbers := true
var _auto_next := false

func _buzz(ms: int) -> void:
	if _preview:
		return
	if _haptics and not OS.has_feature("editor") and DisplayServer.get_name() != "headless":
		Input.vibrate_handheld(ms)

# ---- SPECIAL WAVES (2026-11-10): from stage SPECIAL_FROM about one wave in four comes with a
# twist, named on screen as it starts, so a stage is not ten of the same wave. Never the first
# wave or the last (the boss's). Which waves are special is fixed per stage, so a replay can plan.
#   swarm: nearly twice the bugs, each half as tough      heavy: fewer bugs, much tougher
#   rush:  they fly a third faster, a little weaker        gold:  clear it and a pile of coins drops
const SPECIAL_FROM := 8
static var SPECIAL_WAVE_FROM := 4   # the first wave (counted from 0) that may be a special one (SIM_SPECIAL_WAVE). Was 1: a Swarm as wave 3, before the hero has cards, was the stage 15 / 40 / 41 spike (REVIEW-difficulty-final.md)
const WAVE_KINDS := {
	"swarm": {"name": "SWARM", "text": "twice the enemies, half as tough", "count": 1.9, "hp": 0.5, "col": Color(1.0, 0.6, 0.3)},
	"heavy": {"name": "HEAVY WAVE", "text": "fewer enemies, much tougher", "count": 0.6, "hp": 1.8, "col": Color(0.75, 0.8, 0.9)},
	"rush":  {"name": "RUSH", "text": "they come fast", "hp": 0.85, "speed": 1.3, "col": Color(1.0, 0.45, 0.5)},
	"gold":  {"name": "GOLD RUSH", "text": "clear it for a pile of coins", "col": Color(1.0, 0.82, 0.3)},
}
const WAVE_KIND_ORDER := ["swarm", "heavy", "rush", "gold"]
var _wave_kind := ""
var _wave_hp := 1.0
var _wave_speed := 1.0

func _wave_kind_for(w: int) -> String:
	if stage < SPECIAL_FROM or horde or boss_rush or run_mode or w < SPECIAL_WAVE_FROM or w >= waves.size() - 1:
		return ""
	var h: int = absi((stage * 7919 + w * 104729 + (5003 if elite else 0)) % 1000)
	if h >= 260:
		return ""
	return String(WAVE_KIND_ORDER[absi(stage * 13 + w * 17 + h) % WAVE_KIND_ORDER.size()])

# ------------------------------------------------------------------ THE HIVE MOTHER SHOOTS (Rudy, dev265 playtest:
# "fairly easy; she should shoot as well as hatch, in a variety of ways, maybe a poison effect")
# Between broods she attacks in turn: a FAN of goo, a quick BURST aimed at the hero, and (the full
# boss only) a slow POISON glob: a lighter hit that then eats at him for POISON_T seconds. Her
# mouth lights up HM_WARN seconds before each attack. Angry (under half health) she attacks
# sooner and with more. The young one (mini) only knows the smaller fan and burst.
const HM_EVERY := 2.7   # was 3.6 while only the Hive Mother attacked, and she lived eight seconds
const HM_WARN := 0.6
const POISON_T := 4.0
const POISON_DPS := 0.025     # share of the hero's max health a second (never the last point)
var _poison_t := 0.0

func _boss_mouth(e: Dictionary) -> Vector2:
	if e.type == "thornwing":   # the tip of its body (THORNWING block)
		return EnemyRig.thornwing_tip(e.pos, float(StageData.ENEMIES["thornwing"].size) * 1.35, _thorn_rear(e))
	var hs := _boss_hands(e)
	if not hs.is_empty():
		return hs[int(e.get("hand", 0)) % hs.size()]
	return e.pos + Vector2(0.0, float(e.r) * 0.85)

# WHERE A BOSS FIRES FROM (Rudy 2026-11-26: "not just from a random place on his face"; each boss fires its
# own way). A boss with arms fires from its HANDS, one after the other; a boss with a ring of plates fires
# from the plates as they turn, so its shots leave in a spiral. The others keep the mouth. The places are
# shares of the boss's whole picture (EnemyRig.MACHINES whole); e.dsz = its drawn size, noted in _draw_enemy.
const BOSS_HANDS := {
	"stormheart": [Vector2(0.11, 0.9), Vector2(0.89, 0.9)],     # the two claws
	"monolith":   [Vector2(0.17, 0.8), Vector2(0.83, 0.8)],     # the tips of her blade arms
	"caldera":    [Vector2(0.13, 0.68), Vector2(0.87, 0.68)],   # her two fists of rock
	"queen":      [Vector2(0.38, 0.76), Vector2(0.62, 0.76)],   # the Salvage Queen: the two gun ports low on her hull (her arms are folded in while she fires)
	"prime":      [Vector2(0.07, 0.93), Vector2(0.93, 0.93)],   # the ends of the Sentinel's shield arms
	"overseer":   [Vector2(0.23, 0.96), Vector2(0.77, 0.96)],   # its two grippers
}
const BOSS_RING := {"tempest": 156.0, "refractor": 165.0}     # plates turning round the middle: the ring's radius on the whole picture, in its pixels
const BOSS_RING_N := 6

func _boss_hands(e: Dictionary) -> Array:
	var k := String(e.type)
	var sz: float = float(e.get("dsz", 0.0))
	if sz <= 0.0 or not EnemyRig.is_machine(k):
		return []
	var s: float = sz / 220.0
	var out: Array = []
	if BOSS_RING.has(k):
		var c: Vector2 = EnemyRig.machine_anchor(k, "hold", e.pos, sz)
		for i in BOSS_RING_N:
			var a: float = time_alive * 0.35 + float(e.ph) + float(i) * TAU / float(BOSS_RING_N)
			out.append(c + Vector2(cos(a), sin(a)) * float(BOSS_RING[k]) * s)
	elif BOSS_HANDS.has(k):
		var whole: Vector2 = EnemyRig.MACHINES[k].whole
		for h in BOSS_HANDS[k]:
			out.append(e.pos + (Vector2(h) - Vector2(0.5, 0.5)) * whole * s)
	return out

func _boss_glob(e: Dictionary, dir: Vector2, kind: String, speed: float, at_base: bool = false) -> void:
	var mouth := _boss_mouth(e)
	var gb := {"pos": mouth + dir * 6.0, "vel": dir * speed, "kind": "bossgoo" if kind == "goo" else kind, "ph": rng.randf() * TAU, "boss": true, "base": at_base}   # only a shot AIMED at the base hurts it (_boss_shots_fizzle)
	if kind == "spine":
		gb["dmg"] = GOO_DMG * THORN_SPINE_DMG   # the Thornwing's aimed spines hit like its fan spines (they look the same)
	enemy_bullets.append(gb)
	e.hand = int(e.get("hand", 0)) + 1   # the next shot leaves the next hand / plate
	for k in 3:
		sparks.append({"pos": mouth, "vel": dir.rotated(rng.randf_range(-0.8, 0.8)) * rng.randf_range(30, 90), "life": 0.3,
			"col": Color(0.5, 1.0, 0.35) if kind == "poison" else Color(0.75, 0.4, 1.0)})

# WHAT A BOSS FIRES (2026-11-25: every boss attacks the hero now, not only the Hive Mother; and, Rudy:
# "they can put a target on you and shoot you specifically no matter where you are ... their shots
# should be calculated"). Between broods a boss works through a round of attacks, in turn:
#   AIM     a target mark closes on the hero and follows him for BOSS_LOCK seconds (shorter on later
#           planets), then stops where he is heading; BOSS_LOCK_HOLD later she fires fast shots at that
#           spot. Moving once the mark has stopped dodges it.
#   FAN     a spread of slower shots
#   SPECIAL the Hive Mother's poison, the Salvage Queen's rivet burst, the Caldera Queen's wide lava rain
#   BASE    the same mark, on the dome: a volley at the base (so the player sometimes has to choose)
# A young boss or a mini-boss knows a small fan and, now and then, one aimed shot.
const BOSS_SHOT := {"hive_mother": "goo", "queen": "rivet", "caldera": "lava", "smelter": "lava", "wrecker": "rivet", "monolith": "shard", "refractor": "shard", "stormheart": "arc", "tempest": "arc", "prime": "laser", "overseer": "laser", "thornwing": "spine"}
const BOSS_ROUND := ["aim", "fan", "aim", "special", "base", "fan"]
const ORB_CHARGE := 0.9        # the Stormheart's plasma balls grow in his claws this long before the first throw
const ORB_SPEED := 165.0
const ORB_BIG_SPEED := 105.0
const ORB_R := 11.0            # a plasma ball's size on screen; the big one is ORB_BIG_R
const ORB_BIG_R := 21.0
const BOSS_ROUND_MINI := ["fan", "aim", "fan", "special"]   # a mini-boss has its own move too (2026-11-26)
const BOSS_LOCK := [1.15, 1.0, 0.9, 0.85, 0.8, 0.8]   # seconds the mark follows him, by planet
const BOSS_LOCK_HOLD := 0.3     # then it stands still this long before she fires
const BOSS_LOCK_LEAD := 0.22    # the mark stops this many seconds ahead of him, on the way he is moving
const BOSS_AIM_SPEED := 470.0   # an aimed shot is fast: it is the mark you dodge, not the shot
const BOSS_MARK_R := 34.0       # how far from a stopped mark the autopilot and the test players keep
static var BOSS_ATK := 1.0      # how often bosses attack (a dial for the simulator: SIM_BOSS_ATK; above 1 = more often)

func _boss_col(id: String) -> Color:
	return Color(0.3, 0.9, 1.0) if StageData.SCRAP.has(id) else (Color(1.0, 0.55, 0.15) if StageData.MAGMA.has(id) else (Color(0.78, 0.45, 1.0) if StageData.CRYSTAL.has(id) else (Color(1.0, 0.9, 0.3) if StageData.PLASMA.has(id) else (Color(1.0, 0.2, 0.28) if StageData.SENTINEL.has(id) else Color(1.0, 0.45, 0.75)))))

# the marks that have stopped following: [Vector2] (the autopilot and the test players move out of them)
func _boss_marks() -> Array:
	var out: Array = []
	for e in enemies:
		if e.has("lock") and float(e.lock.t) <= 0.0 and not bool(e.lock.base):
			out.append(Vector2(e.lock.at))
		if e.has("sig") and String(e.sig.kind) == "beam":   # the Sentinel s beam: where it is at his height, and the side it has come from, so he flees ahead of it
			var bo: Vector2 = _beam_eye(e)
			var bd: Vector2 = Vector2.DOWN.rotated(_beam_ang(e.sig) if float(e.sig.sweep) >= 0.0 else -BEAM_SIG_ARC * float(e.sig.dir))
			if bd.y > 0.05:
				var bx: float = bo.x + bd.x * (soldier_pos.y - bo.y) / bd.y
				for off in [0.0, 45.0, 90.0]:
					out.append(Vector2(bx + off * float(e.sig.dir), soldier_pos.y))
	return out

func _boss_attack(e: Dictionary, delta: float) -> void:
	if float(e.get("laying", 0.0)) > 0.0 or float(e.get("freeze_t", 0.0)) > 0.0:
		e.erase("lock")
		return   # busy hatching, or frozen
	var mini: bool = e.get("mini", false)
	var enraged: bool = e.hp < e.hp_max * 0.5
	var shot: String = String(BOSS_SHOT.get(String(e.type), "goo"))
	var aim: Vector2 = (soldier_pos - _boss_mouth(e)).normalized()
	if _boss_sig(e, delta, shot):
		return
	if e.has("charge"):   # THE STORMHEART'S THROW: the balls grow in his claws, then leave one by one
		var ch: Dictionary = e.charge
		ch.t = float(ch.t) - delta
		if float(ch.t) > 0.0:
			return
		var hs := _boss_hands(e)
		var left: int = int(ch.left)
		var big: bool = left == 1 and int(ch.n) == 3   # angry: a third, big and slow, from both claws together
		var from: Vector2 = _boss_mouth(e)
		if big and hs.size() >= 2:
			from = (Vector2(hs[0]) + Vector2(hs[1])) * 0.5 + Vector2(0.0, 14.0)
		elif not hs.is_empty():
			from = hs[(int(ch.n) - left) % hs.size()]
		var od: Vector2 = (soldier_pos - from).normalized()
		enemy_bullets.append({"pos": from, "vel": od * (ORB_BIG_SPEED if big else ORB_SPEED), "kind": "orb", "big": big, "ph": rng.randf() * TAU, "boss": true, "base": false})
		Sfx.play("spit", 0.6 if big else 0.9)
		ch.left = left - 1
		ch.t = 0.75 if (left - 1 == 1 and int(ch.n) == 3) else 0.4
		if int(ch.left) <= 0:
			e.erase("charge")
		return
	# the target mark: it follows, it stops, she fires
	if e.has("lock"):
		var lk: Dictionary = e.lock
		if float(lk.t) > 0.0:
			lk.t = float(lk.t) - delta
			if not bool(lk.base):
				lk.vel = Vector2(lk.vel).lerp((soldier_pos - Vector2(lk.last)) / maxf(delta, 0.001), minf(1.0, delta * 8.0))
				lk.last = soldier_pos
				lk.at = soldier_pos
				if float(lk.t) <= 0.0:   # it stops: a little ahead of him, on the way he is moving
					var led: Vector2 = soldier_pos + Vector2(lk.vel).limit_length(260.0) * BOSS_LOCK_LEAD
					lk.at = Vector2(clampf(led.x, 24.0, FIELD_W - 24.0), led.y)
			if float(lk.t) <= 0.0:
				Sfx.play("spit", 1.6)
			return
		lk.hold = float(lk.hold) - delta
		if float(lk.hold) > 0.0:
			return
		var to: Vector2 = (Vector2(lk.at) - _boss_mouth(e)).normalized()
		var vn: int = 5 if bool(lk.base) else ((1 if mini else 2) + (1 if enraged else 0))
		_boss_glob(e, to, shot, BOSS_AIM_SPEED, bool(lk.base))
		e.atk_base = bool(lk.base)
		e.atk_left = vn - 1
		e.atk_gap = 0.12
		e.atk_dir = to
		e.atk_at = Vector2(lk.at)
		e.erase("lock")
		Sfx.play("spit", 1.2)
		return
	# the rest of a burst
	if int(e.get("atk_left", 0)) > 0:
		e.atk_gap = float(e.get("atk_gap", 0.0)) - delta
		if float(e.atk_gap) <= 0.0:
			e.atk_left = int(e.atk_left) - 1
			if e.has("atk_dir"):   # the rest of an aimed volley: the same line
				e.atk_gap = 0.12
				_boss_glob(e, (Vector2(e.get("atk_at", _boss_mouth(e) + Vector2(e.atk_dir))) - _boss_mouth(e)).normalized(), shot, float(e.get("atk_v", BOSS_AIM_SPEED)), bool(e.get("atk_base", false)))
				if e.has("atk_bid"):   # ENEMY STYLES: a rivet of the Queen's burst (it lands at most once)
					enemy_bullets[-1]["bid"] = int(e.atk_bid)
			else:
				e.atk_gap = 0.22
				_boss_glob(e, aim.rotated(rng.randf_range(-0.06, 0.06)), shot, 170.0)
			Sfx.play("spit", rng.randf_range(1.0, 1.15))
		return
	e.erase("atk_dir")
	e.erase("atk_at")
	e.erase("atk_v")
	e.erase("atk_bid")
	var before: float = float(e.get("atk_t", 2.2))
	e.atk_t = before - delta * BOSS_ATK * _planet_boss(BOSS_PLANET_ATK, 0)
	if before > HM_WARN and float(e.atk_t) <= HM_WARN:
		Sfx.play("spit", 0.8)   # the warning starts
	if float(e.atk_t) > 0.0:
		return
	e.atk_t = HM_EVERY * (1.3 if mini else 1.0) * (0.72 if enraged else 1.0)
	var seq: Array = THORN_ROUND if e.type == "thornwing" else _boss_round(e)   # (the Thornwing: its own round, THORNWING block; ENEMY STYLES: the crane Queen hers, QUEEN_ROUND)
	var kind: String = seq[int(e.get("atk_n", 0)) % seq.size()]
	e.atk_n = int(e.get("atk_n", 0)) + 1
	match kind:
		"aim", "base":
			if _spots.size() + _boss_marks_live() >= SPOT_BUDGET:   # SPOTTERS: at most SPOT_BUDGET circles and marks at once: she waits a breath
				e.atk_t = 0.25
				e.atk_n = int(e.atk_n) - 1
				_spot_boss_due = time_alive + 0.6   # (no new circle meanwhile: she is next)
				return
			var at_base: bool = kind == "base"
			var lt: float = float(BOSS_LOCK[clampi(StageData.area_index(_cstage()), 0, BOSS_LOCK.size() - 1)]) * (1.15 if mini else 1.0)
			e.lock = {"t": lt, "max": lt, "hold": BOSS_LOCK_HOLD, "base": at_base, "last": soldier_pos, "vel": Vector2.ZERO,
				"at": Vector2(FIELD_W * 0.5 + rng.randf_range(-150.0, 150.0), BASE_Y - DOME_RY * 0.55) if at_base else soldier_pos}
			Sfx.play("spit", 1.4)
		"fan":
			var n: int = 3 if mini else (7 if enraged else 5)
			var spread: float = 0.55 if mini else 0.95
			for i in n:
				_boss_glob(e, aim.rotated(lerpf(-spread * 0.5, spread * 0.5, float(i) / float(n - 1))), shot, 135.0)
			Sfx.play("spit")
		"spines", "wall":   # the Thornwing's own two (THORNWING block)
			_thorn_start(e, kind, enraged)
		"burst":   # ENEMY STYLES: the crane Queen's burst, three rivets on one line through where he is (it lands at most once)
			_burst_id += 1
			_boss_glob(e, aim, shot, QUEEN_BURST_V)
			enemy_bullets[-1]["bid"] = _burst_id
			e.atk_left = BURST_N - 1
			e.atk_gap = BURST_GAP
			e.atk_dir = aim
			e.atk_at = soldier_pos
			e.atk_v = QUEEN_BURST_V
			e.atk_bid = _burst_id
			e.atk_base = false
			_ways_count("bursts")
			Sfx.play("spit", 1.1)
		_:   # the special
			if _boss_sig_start(e, enraged, shot):
				pass
			elif e.type == "hive_mother" and not mini:   # poison: one slow glob, two when angry
				_boss_glob(e, aim, "poison", 112.0)
				if enraged:
					_boss_glob(e, aim.rotated(0.4 if rng.randf() < 0.5 else -0.4), "poison", 112.0)
				Sfx.play("spit", 0.7)
			elif e.type == "caldera":   # a wide rain of lava across the whole sky
				var rn: int = 9 if enraged else 7
				for i in rn:
					_boss_glob(e, Vector2.DOWN.rotated(lerpf(-1.0, 1.0, float(i) / float(rn - 1)) + rng.randf_range(-0.05, 0.05)), shot, 120.0)
				Sfx.play("spit", 0.7)
			elif e.type == "stormheart":   # a ball of plasma in each claw, thrown left then right
				e.charge = {"t": ORB_CHARGE, "max": ORB_CHARGE, "n": 3 if enraged else 2, "left": 3 if enraged else 2}
				Sfx.play("spit", 0.5)
			else:   # the burst: the first now, the rest a beat apart
				_boss_glob(e, aim, shot, 170.0)
				e.atk_left = 3 + (1 if enraged else 0)
				e.atk_gap = 0.22
				Sfx.play("spit", 1.1)

# ------------------------------------------------------------------ SIGNATURE MOVES
# Every boss has ONE move that is its own (Rudy 2026-11-26: "someone feels like they're facing a boss and
# not just a static image that shoots"). It takes the SPECIAL place in the round (BOSS_ROUND), is fired
# from the boss's own parts, and always shows before it comes. e.sig = its state while it runs.
#   Monolith Queen  SLASH    a blade lights, then throws a wide crescent at where the hero stood: fly aside
#   Refractor       SPIRAL   its turning plates fire one after the other: the shots leave as a spiral
#   Tempest         SPOKES   lightning runs round the plates, then all six fire outward at once, twice
#   Salvage Queen   SWEEP    a fast volley of rivets, arm by arm, raked across the hero
#   The Sentinel    BEAM     a thin line from the eye shows where it starts, then a beam sweeps the sky once
#   Overseer        PINCER   both grippers fire at once, one shot either side of the hero, then both at him
#   Smelter         GOUT     a tight clump of lava at different speeds
#   Stormheart      (e.charge, above: a ball of plasma from each claw)
#   Hive Mother poison, Caldera Queen lava rain, Wrecker burst: as before.
const SIG_WARN := 0.7
const CRES_W := 150.0          # how wide the Monolith's crescent is (the screen is 480)
const CRES_SPEED := 175.0
const BEAM_SIG_WARN := 0.9
const BEAM_SIG_T := 1.6        # the Sentinel's beam crosses the sky in this long
const BEAM_SIG_ARC := 0.72     # ... from this far out on the hero s side of straight down (radians) ...
const BEAM_SIG_END := 0.2      # ... to this far past it: about a third of the sky stays safe

func _boss_sig_start(e: Dictionary, enraged: bool, shot: String) -> bool:
	match String(e.type):
		"monolith":
			e.sig = {"kind": "slash", "t": SIG_WARN, "max": SIG_WARN, "left": 3 if enraged else 2, "side": 0 if rng.randf() < 0.5 else 1, "cx": soldier_pos.x}
		"refractor":
			e.sig = {"kind": "spiral", "t": 0.5, "max": 0.5, "left": 18 if enraged else 12, "i": 0}
		"tempest":
			e.sig = {"kind": "spokes", "t": SIG_WARN, "max": SIG_WARN, "left": 3 if enraged else 2}
		"queen":
			var qn: int = 10 if enraged else 8
			e.sig = {"kind": "sweep", "t": 0.45, "max": 0.45, "left": qn, "n": qn, "dir": 1.0 if rng.randf() < 0.5 else -1.0}
		"prime":
			e.sig = {"kind": "beam", "t": BEAM_SIG_WARN, "max": BEAM_SIG_WARN, "dir": 1.0 if soldier_pos.x > e.pos.x else -1.0, "sweep": -1.0, "hit": false}
		"overseer":
			e.sig = {"kind": "pincer", "t": SIG_WARN, "max": SIG_WARN, "left": 2}
		"smelter":
			var ga: Vector2 = (soldier_pos - _boss_mouth(e)).normalized()
			for i in 6:
				_boss_glob(e, ga.rotated(rng.randf_range(-0.17, 0.17)), shot, rng.randf_range(105.0, 195.0))
			Sfx.play("spit", 0.7)
			return true
		_:
			return false
	Sfx.play("spit", 0.5)
	return true

# true while the move is running (the boss does nothing else meanwhile)
func _boss_sig(e: Dictionary, delta: float, shot: String) -> bool:
	if not e.has("sig"):
		return false
	var sg: Dictionary = e.sig
	sg.t = float(sg.t) - delta
	if String(sg.kind) == "spines" or String(sg.kind) == "wall":   # the Thornwing (THORNWING block)
		return _thorn_sig(e, sg)
	var hs := _boss_hands(e)
	match String(sg.kind):
		"slash":
			if float(sg.t) > 0.0:
				return true
			var from: Vector2 = hs[int(sg.side) % hs.size()] if not hs.is_empty() else _boss_mouth(e)
			var to := Vector2(clampf(float(sg.cx), CRES_W * 0.4, FIELD_W - CRES_W * 0.4), soldier_pos.y)
			enemy_bullets.append({"pos": from, "vel": (to - from).normalized() * CRES_SPEED, "kind": "crescent", "ph": 0.0, "boss": true, "base": false, "dmg": GOO_DMG * CRES_DMG})
			Sfx.play("spit", 0.75)
			sg.left = int(sg.left) - 1
			sg.side = 1 - int(sg.side)
			sg.cx = soldier_pos.x
			sg.t = SIG_WARN * 0.85
			sg.max = SIG_WARN * 0.85
		"spiral":
			if float(sg.t) > 0.0:
				return true
			if not hs.is_empty():
				var c: Vector2 = EnemyRig.machine_anchor(String(e.type), "hold", e.pos, float(e.get("dsz", 0.0)))
				var p: Vector2 = hs[int(sg.i) % hs.size()]
				enemy_bullets.append({"pos": p, "vel": (p - c).normalized() * 135.0, "kind": shot, "ph": rng.randf() * TAU, "boss": true, "base": false})
				Sfx.play("spit", 1.3)
			sg.i = int(sg.i) + 1
			sg.left = int(sg.left) - 1
			sg.t = 0.085
			sg.max = 0.085
		"spokes":
			if float(sg.t) > 0.0:
				return true
			if not hs.is_empty():
				var c2: Vector2 = EnemyRig.machine_anchor(String(e.type), "hold", e.pos, float(e.get("dsz", 0.0)))
				for p2 in hs:
					enemy_bullets.append({"pos": p2, "vel": (Vector2(p2) - c2).normalized() * 150.0, "kind": shot, "ph": rng.randf() * TAU, "boss": true, "base": false})
				Sfx.play("spit", 0.8)
			sg.left = int(sg.left) - 1
			sg.t = 0.6
			sg.max = 0.6
		"sweep":
			if float(sg.t) > 0.0:
				return true
			var k: float = float(int(sg.n) - int(sg.left)) / maxf(float(int(sg.n) - 1), 1.0)
			var sa: Vector2 = (soldier_pos - _boss_mouth(e)).normalized()
			_boss_glob(e, sa.rotated(lerpf(-0.42, 0.42, k) * float(sg.dir)), shot, 215.0)
			Sfx.play("spit", 1.25)
			sg.left = int(sg.left) - 1
			sg.t = 0.1
			sg.max = 0.1
		"beam":
			if float(sg.sweep) < 0.0:
				if float(sg.t) > 0.0:
					return true
				sg.sweep = 0.0
				Sfx.play("spit", 0.45)
				return true
			sg.sweep = float(sg.sweep) + delta / BEAM_SIG_T
			var o: Vector2 = _beam_eye(e)
			var d: Vector2 = Vector2.DOWN.rotated(_beam_ang(sg))
			var rel: Vector2 = soldier_pos - o
			var along: float = rel.dot(d)
			if not bool(sg.hit) and along > 0.0 and absf(rel.dot(Vector2(-d.y, d.x))) < 13.0:
				sg.hit = true   # the beam passes over him once: one hit, not one a frame
				if inv_t <= 0.0:
					stat_hit_bullet += 1
				_hurt_pilot(GOO_DMG)
			if float(sg.sweep) >= 1.0:
				e.erase("sig")
			return true
		"pincer":
			if float(sg.t) > 0.0:
				return true
			var wide: bool = int(sg.left) == 2
			for i in mini(hs.size(), 2):
				var tgt: Vector2 = soldier_pos + Vector2((-46.0 if i == 0 else 46.0) if wide else 0.0, 0.0)
				enemy_bullets.append({"pos": hs[i], "vel": (tgt - Vector2(hs[i])).normalized() * 290.0, "kind": shot, "ph": rng.randf() * TAU, "boss": true, "base": false})
			Sfx.play("spit", 1.1)
			sg.left = int(sg.left) - 1
			sg.t = 0.45
			sg.max = 0.45
	if int(sg.get("left", 1)) <= 0:
		e.erase("sig")
	return true

# ------------------------------------------------------------------ THE THORNWING (the Hive's mini-boss, Rudy 2026-12-02)
# The Hive Mother was both the Hive's mini-boss and its boss. The Thornwing is the Hive's own mini-boss
# (stage 5, and wherever StageData.FAMILY_BOSS[0][0] is met: Horde, Boss Rush, the Expedition). It has no
# sacs and no brood: it fights with venom (Rudy: "more spread shots, maybe like a wall of poison"). Its round
# is THORN_ROUND (spines, wall, spines, aim), taken in turn between pauses like every boss's:
#   SPINES  it rears back (claws spread, venom light at its tip, faint lines show the fan) for THORN_REAR s,
#           then throws a fan of slow venom spines at the hero: 3, 4 when angry (5 for a grown one)
#   AIM     the target mark every boss has (the mark follows him, stops, the shots come there)
#   WALL    it rears for THORN_WALL_REAR s while a dotted line shows where the wall will be and two
#           posts show its ONE gap; then a wall of poison mist drifts down the whole sky at
#           THORN_WALL_SPEED. Touching it outside the gap: a light hit and the Hive Mother's poison.
# The gap is never at the edge of the screen and always a short slide from where the hero was. After each
# attack it hangs open for THORN_SPENT s. While it rears and hangs open its weak point is open (WEAK_MULT).
# Poison and spines hurt the hero only: a spine that misses him fizzles on the force field like every boss
# shot aimed at him (_boss_shots_fizzle), and a wall thins away above the dome. No new text on the screen.
const THORN_ROUND := ["spines", "wall", "spines", "aim"]   # the wall second: every fight with it sees one (last, most fights ended before it came)
const THORN_REAR := 0.65          # it rears back this long before a fan of spines
const THORN_WALL_REAR := 0.95     # ... and this long before it breathes a wall
const THORN_SPENT := 0.8          # after either it hangs open this long (still weak), then goes on
const THORN_SPINE_SPEED := 150.0  # slow: a fan is read and slipped through, not out-raced
const THORN_STEP := 0.26          # radians between two spines of a fan (about 100 px apart half a screen away)
static var THORN_SPINE_DMG := 0.6     # a spine's hit, against an ordinary boss shot (GOO_DMG)   (SIM_THORN_SPINE_DMG)
static var THORN_WALL_SPEED := 72.0   # px a second down the sky; angry x THORN_WALL_RAGE           (SIM_THORN_WALL_SPEED)
const THORN_WALL_RAGE := 1.2
const THORN_HOVER_DROP := 28.0    # it hovers this much lower than other bosses: drawn at size 120 (was 104) its tail reached the boss bar
const THORN_GAP := 96.0           # the gap's width (the hero is about 28 wide; was 124: Rudy 2026-12-05, harder to slip through)
const THORN_WALL_H := 28.0        # how thick the mist is
const THORN_GAP_EDGE := 100.0     # the gap's middle stays this far from either side of the screen
const THORN_GAP_NEAR := Vector2(70.0, 190.0)   # and this far (least, most) to one side of where the hero was
static var THORN_WALL_DMG := 0.5  # the mist's hit, against an ordinary boss shot; then poison for POISON_T s
var _thorn_walls: Array = []      # {y, gap, v, hit, fade, born}
var stat_thorn := {}              # what the test player measures: fans, walls, wall_hits

func _thorn_reset() -> void:
	_thorn_walls.clear()
	stat_thorn = {"fans": 0, "walls": 0, "wall_hits": 0}

# 0 -> 1 while it rears back, 1 -> 0 while it hangs open after the attack
func _thorn_rear(e: Dictionary) -> float:
	if not e.has("sig"):
		return 0.0
	var sg: Dictionary = e.sig
	if String(sg.kind) != "spines" and String(sg.kind) != "wall":
		return 0.0
	var k: float = clampf(float(sg.t) / maxf(float(sg.max), 0.01), 0.0, 1.0)
	return k if bool(sg.fired) else 1.0 - k

func _thorn_start(e: Dictionary, kind: String, enraged: bool) -> void:
	if kind == "spines":
		var n: int = (3 if e.get("mini", false) else 4) + (1 if enraged else 0)
		e.sig = {"kind": "spines", "t": THORN_REAR, "max": THORN_REAR, "fired": false, "n": n, "side": -1.0 if rng.randf() < 0.5 else 1.0}
		Sfx.play("spit", 0.55)
		return
	# the wall: its gap a short slide to one side of him, never by the edge of the screen
	var lo: float = THORN_GAP_EDGE
	var hi: float = FIELD_W - THORN_GAP_EDGE
	var side: float = -1.0 if rng.randf() < 0.5 else 1.0
	var gx: float = soldier_pos.x + side * rng.randf_range(THORN_GAP_NEAR.x, THORN_GAP_NEAR.y)
	if gx < lo or gx > hi:   # no room that way: the other side
		gx = soldier_pos.x - side * rng.randf_range(THORN_GAP_NEAR.x, THORN_GAP_NEAR.y)
	gx = clampf(gx, lo, hi)
	e.sig = {"kind": "wall", "t": THORN_WALL_REAR, "max": THORN_WALL_REAR, "fired": false, "gap": gx, "fast": enraged}
	Sfx.play("spit", 0.4)

# the move while it runs (from _boss_sig; sg.t has already been counted down): true = it does nothing else
func _thorn_sig(e: Dictionary, sg: Dictionary) -> bool:
	if float(sg.t) > 0.0:
		return true
	if bool(sg.fired):   # done hanging open
		e.erase("sig")
		return true
	var tip: Vector2 = _boss_mouth(e)
	if String(sg.kind) == "spines":
		var n: int = int(sg.n)
		var aim: Vector2 = (soldier_pos - tip).normalized()
		var first: float = -float(n - 1) * 0.5 * THORN_STEP
		if n % 2 == 0:   # an even fan: shifted half a step, so one spine still flies at him
			first += THORN_STEP * 0.5 * float(sg.side)
		for i in n:
			var d: Vector2 = aim.rotated(first + float(i) * THORN_STEP)
			enemy_bullets.append({"pos": tip + d * 6.0, "vel": d * THORN_SPINE_SPEED, "kind": "spine", "ph": rng.randf() * TAU, "boss": true, "base": false, "dmg": GOO_DMG * THORN_SPINE_DMG})
		for k in 6:
			sparks.append({"pos": tip, "vel": aim.rotated(rng.randf_range(-0.9, 0.9)) * rng.randf_range(40, 110), "life": 0.35, "col": Color(0.55, 1.0, 0.35)})
		stat_thorn.fans = int(stat_thorn.get("fans", 0)) + 1
		Sfx.play("spit", 0.85)
	else:
		_thorn_walls.append({"y": tip.y + 34.0, "gap": float(sg.gap), "v": THORN_WALL_SPEED * (THORN_WALL_RAGE if bool(sg.fast) else 1.0), "hit": false, "fade": 1.0, "born": 0.0})
		_burst(tip + Vector2(0.0, 20.0), 30.0, Color(0.5, 1.0, 0.35), 16)
		stat_thorn.walls = int(stat_thorn.get("walls", 0)) + 1
		Sfx.play("spit", 0.5)
	sg.fired = true
	sg.t = THORN_SPENT
	sg.max = THORN_SPENT
	return true

# the walls drift down; touching one outside its gap: a light hit and the poison (once a wall)
func _thorn_tick(delta: float) -> void:
	if _thorn_walls.is_empty():
		return
	var alive := false   # once no Thornwing is left, its walls thin away harmlessly (review fix)
	for o in enemies:
		if o.type == "thornwing" and float(o.hp) > 0.0:
			alive = true
			break
	var keep: Array = []
	for w in _thorn_walls:
		w.born = float(w.born) + delta
		w.y = float(w.y) + float(w.v) * delta
		if not bool(w.hit) and float(w.fade) >= 1.0 and absf(soldier_pos.y - float(w.y)) < THORN_WALL_H * 0.5 + 8.0 and absf(soldier_pos.x - float(w.gap)) > THORN_GAP * 0.5 - 10.0:
			w.hit = true
			if _hurt_pilot(GOO_DMG * THORN_WALL_DMG):   # the poison only when the hit lands (not through the Guard drone or a Decoy dodge)
				stat_hit_bullet += 1
				stat_thorn.wall_hits = int(stat_thorn.get("wall_hits", 0)) + 1
				_poison_t = POISON_T
			_burst(soldier_pos, 14.0, Color(0.5, 1.0, 0.35), 10)
		if not alive or (float(w.y) > BASE_Y - DOME_RY - 16.0 and float(w.y) > soldier_pos.y + THORN_WALL_H):   # it thins away above the dome once it is past him (the base is not its target), or once the Thornwing is gone; a thinning wall no longer hurts
			w.fade = float(w.fade) - delta * 2.5
		if float(w.fade) > 0.0:
			keep.append(w)
	_thorn_walls = keep

# for the autopilot and the test players: how near a wall's mist comes to `p` in `t` seconds. In the gap it
# is safe (more so in its middle); outside it, it grows dangerous as the wall nears, a little less nearer the gap,
# so a slide toward the gap always looks better than staying put
func _thorn_threat(p: Vector2, t: float) -> float:
	var worst := 9999.0
	for w in _thorn_walls:
		if float(w.fade) < 1.0:
			continue
		var wy: float = float(w.y) + float(w.v) * t
		if wy > p.y + THORN_WALL_H:
			continue   # it has passed him
		var out: float = absf(p.x - float(w.gap)) - (THORN_GAP * 0.5 - 18.0)
		if out <= 0.0:
			worst = minf(worst, 60.0 - out)
		else:
			worst = minf(worst, maxf(absf(p.y - wy) - THORN_WALL_H * 0.5 - 10.0, 0.0) * 0.25 - out * 0.1)
	return worst

# the Thornwing itself, its warning while it rears (the fan's lines, the wall's line and gap), and the target mark
func _thorn_draw(e: Dictionary, size: float, a: float, bright: float) -> void:
	var rear: float = _thorn_rear(e)
	var wall: bool = e.has("sig") and String(e.sig.kind) == "wall"
	EnemyRig.draw_thornwing(self, e.pos, size, time_alive, float(e.ph), rear, a, bright, wall)
	if not e.get("arrived", false) or e.has("dying"):
		return
	if e.has("lock"):
		_draw_boss_warn(e, size)
		return
	if not e.has("sig") or bool(e.sig.get("fired", true)):
		return
	var sg: Dictionary = e.sig
	var k: float = rear
	var venom := Color(0.55, 1.0, 0.35)
	var tip: Vector2 = _boss_mouth(e)
	if String(sg.kind) == "spines":   # faint lines where the fan will fly
		var n: int = int(sg.n)
		var aim: Vector2 = (soldier_pos - tip).normalized()
		var first: float = -float(n - 1) * 0.5 * THORN_STEP + (THORN_STEP * 0.5 * float(sg.side) if n % 2 == 0 else 0.0)
		for i in n:
			var d: Vector2 = aim.rotated(first + float(i) * THORN_STEP)
			draw_line(tip + d * 14.0, tip + d * (40.0 + 70.0 * k), Color(venom, 0.15 + 0.5 * k), 1.6, true)
		return
	# the wall to come: a dotted line across the sky, two posts at its gap
	var y: float = tip.y + 34.0
	var gl: float = float(sg.gap) - THORN_GAP * 0.5
	var gr: float = float(sg.gap) + THORN_GAP * 0.5
	var x: float = 6.0
	while x < FIELD_W - 6.0:
		if x + 10.0 < gl or x > gr:
			draw_line(Vector2(x, y), Vector2(minf(x + 10.0, FIELD_W), y), Color(venom, 0.2 + 0.55 * k), 2.0, true)
		x += 18.0
	for gx in [gl, gr]:
		draw_line(Vector2(gx, y - 14.0 - 6.0 * k), Vector2(gx, y + 14.0 + 6.0 * k), Color(0.85, 1.0, 0.6, 0.35 + 0.6 * k), 2.5, true)

# LUNA'S WALL (5 Dec 2026, art_src/thornwing_wall, tools/cut_thorn_wall.gd -> fx/boss/thorn_wall_seg / _end): her
# band of mist and brambles laid along each side, overlapping and drifting slowly, and her curled tip closing each
# side of the gap (mirrored on the right). The files are twice the drawn size (THORN_WALL_K). Without them, the
# code-drawn puffs below.
const THORN_WALL_K := 0.45

func _thorn_draw_art_wall(y: float, gl: float, gr: float, a: float) -> void:
	var seg: Texture2D = _bfx["thorn_wall_seg"]
	var tip: Texture2D = _bfx["thorn_wall_end"]
	var ws: float = seg.get_width() * THORN_WALL_K
	var hs: float = seg.get_height() * THORN_WALL_K
	var we: float = tip.get_width() * THORN_WALL_K
	var he: float = tip.get_height() * THORN_WALL_K
	var step: float = ws * 0.7
	var drift: float = fmod(time_alive * 9.0, step)
	var mod := Color(1, 1, 1, a)
	# the left side: band pieces from off the left edge up to under its tip, the last one cut where the tip covers it
	var stop_l: float = gl - we * 0.5
	var x: float = -ws * 0.5 - step + drift
	var i := 0
	while x < stop_l:
		var w_draw: float = minf(ws, stop_l - x)
		var bob: float = sin(time_alive * 1.6 + float(i) * 1.3) * 2.0
		draw_texture_rect_region(seg, Rect2(x, y - hs * 0.5 + bob, w_draw, hs), Rect2(0, 0, w_draw / THORN_WALL_K, seg.get_height()), mod)
		x += step
		i += 1
	# the right side: from under its tip to off the right edge, the first piece cut where the tip covers it
	var start_r: float = gr + we * 0.5
	x = FIELD_W + ws * 0.5 + step - drift - ws
	i = 0
	while x + ws > start_r:
		var x0: float = maxf(x, start_r)
		var cut: float = x0 - x
		var bob: float = sin(time_alive * 1.6 + float(i) * 1.3 + 2.0) * 2.0
		draw_texture_rect_region(seg, Rect2(x0, y - hs * 0.5 + bob, ws - cut, hs), Rect2(cut / THORN_WALL_K, 0, (ws - cut) / THORN_WALL_K, seg.get_height()), mod)
		x -= step
		i += 1
	# the two tips: hers faces right (the left side's); mirrored for the right side
	draw_texture_rect(tip, Rect2(gl - we, y - he * 0.5, we, he), false, mod)
	draw_set_transform(Vector2(gr, y), 0.0, Vector2(-1.0, 1.0))
	draw_texture_rect(tip, Rect2(-we, -he * 0.5, we, he), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _thorn_draw_walls() -> void:
	var art: bool = _bfx.has("thorn_wall_seg") and _bfx.has("thorn_wall_end")
	for w in _thorn_walls:
		var a: float = clampf(float(w.fade), 0.0, 1.0) * smoothstep(0.0, 0.3, float(w.born))
		var y: float = float(w.y)
		var gl: float = float(w.gap) - THORN_GAP * 0.5
		var gr: float = float(w.gap) + THORN_GAP * 0.5
		if art:
			_thorn_draw_art_wall(y, gl, gr, a)
			continue
		for seg in [Vector2(-10.0, gl), Vector2(gr, FIELD_W + 10.0)]:
			var x: float = seg.x + 8.0
			while x < seg.y - 6.0:
				var wob: float = sin(time_alive * 2.2 + x * 0.05)
				var r: float = THORN_WALL_H * 0.62 * (1.0 + 0.14 * sin(time_alive * 3.1 + x * 0.09))
				var jy: float = sin(x * 1.7) * 4.0   # not a row of beads: each puff a little up or down
				Backdrop.dot(self, Vector2(x + 4.0, y + jy * 0.5 - wob * 2.0), r * 1.45, Color(0.3, 0.75, 0.2, 0.1 * a))   # the soft edge of the mist
				Backdrop.dot(self, Vector2(x, y + jy + wob * 3.0), r, Color(0.32, 0.8, 0.22, 0.3 * a))
				Backdrop.dot(self, Vector2(x + 5.0, y - 2.0 - jy * 0.5 + wob * 2.0), r * 0.5, Color(0.7, 1.0, 0.5, 0.2 * a))
				x += 15.0
			draw_line(Vector2(maxf(seg.x, 0.0), y - THORN_WALL_H * 0.5), Vector2(minf(seg.y, FIELD_W), y - THORN_WALL_H * 0.5), Color(0.7, 1.0, 0.5, 0.35 * a), 1.2, true)
			draw_line(Vector2(maxf(seg.x, 0.0), y + THORN_WALL_H * 0.5), Vector2(minf(seg.y, FIELD_W), y + THORN_WALL_H * 0.5), Color(0.7, 1.0, 0.5, 0.35 * a), 1.2, true)
		for gx in [gl, gr]:   # the gap's edges stand out
			draw_line(Vector2(gx, y - THORN_WALL_H * 0.75), Vector2(gx, y + THORN_WALL_H * 0.75), Color(0.85, 1.0, 0.6, 0.9 * a), 2.5, true)

# a venom spine: a gold needle with a green tip and a thin white core (a boss shot: it cannot be shot down)
func _thorn_draw_spine(c: CanvasItem, eb: Dictionary) -> void:
	var d: Vector2 = Vector2(eb.vel).normalized()
	var p: Vector2 = eb.pos
	Backdrop.dot(c, p, 11.0, Color(0.5, 1.0, 0.3, 0.3))
	c.draw_line(p - d * 28.0, p - d * 5.0, Color(0.9, 0.72, 0.3, 0.95), 4.2, true)
	c.draw_line(p - d * 9.0, p + d * 6.0, Color(0.6, 1.0, 0.4), 5.0, true)
	c.draw_line(p - d * 22.0, p + d * 4.0, Color(1.0, 1.0, 0.9, 0.8), 1.3, true)

func _dbg_thorn(what: String = "spines") -> void:   # capture hook: CAP_CALL="_dbg_thorn|spines" or "_dbg_thorn|wall" (or "fan" / "walldrift": the attack under way)
	wave_spawn_t = 99.0
	wave_queue.clear()
	enemies.clear()
	_spawn("thornwing")
	var e: Dictionary = enemies[enemies.size() - 1]
	e.erase("intro")
	e.pos = Vector2(FIELD_W * 0.5, 220.0)
	e.arrived = true
	e.hp = e.hp_max * 1000.0
	e.hp_max = e.hp
	e.atk_t = 99.0
	_ann_reset()
	soldier_pos = Vector2(FIELD_W * 0.5 - 40.0, BASE_Y - 200.0)
	time_alive = maxf(time_alive, 6.0)   # (the stage-start star card is gone)
	match what:
		"spines", "fan":
			_thorn_start(e, "spines", false)
			if what == "fan":
				e.sig.t = 0.0
				_thorn_sig(e, e.sig)
				for eb in enemy_bullets:
					eb.pos = Vector2(eb.pos) + Vector2(eb.vel) * 1.1
		_:
			_thorn_start(e, "wall", false)
			if what == "walldrift":
				e.sig.t = 0.0
				_thorn_sig(e, e.sig)
				_thorn_walls[0].y = float(_thorn_walls[0].y) + 170.0
				_thorn_walls[0].born = 1.0

func _beam_eye(e: Dictionary) -> Vector2:
	return EnemyRig.machine_anchor(String(e.type), "hold", e.pos, float(e.get("dsz", 0.0)))

func _beam_ang(sg: Dictionary) -> float:
	return lerpf(-BEAM_SIG_ARC, BEAM_SIG_END, clampf(float(sg.sweep), 0.0, 1.0)) * float(sg.dir)   # it starts on the hero s side and stops a little past the middle: the far side is safe

# does this enemy shot touch the hero? (a plasma ball is bigger than a shot; a crescent is a wide thin bar)
func _eb_hit(b: Dictionary) -> bool:
	var kind := String(b.get("kind", ""))
	if kind == "crescent":
		var d: Vector2 = Vector2(b.vel).normalized()
		var rel: Vector2 = soldier_pos - Vector2(b.pos)
		return absf(rel.dot(d)) < 13.0 and absf(rel.dot(Vector2(-d.y, d.x))) < CRES_W * 0.5
	if kind == "orb":
		return b.pos.distance_to(soldier_pos) < (ORB_BIG_R if b.get("big", false) else ORB_R) + 7.0
	if kind == "msl" and float(b.get("fuel", 0.0)) <= 0.0:
		return false   # HOMING MISSILES: a tumbling missile is harmless
	return b.pos.distance_to(soldier_pos) < 14.0

# the Monolith's crescent: a wide thin bow of violet light, bulging the way it flies
func _draw_crescent(p: Vector2, d: Vector2, a: float) -> void:
	if _bfx.has("crescent"):   # Luna s bow of light, on the light layer
		_bfx_add({"k": "cres", "pos": p, "dir": d, "a": a})
		return
	var rad: float = CRES_W * 0.62
	var c: Vector2 = p - d * rad * 0.59   # so the ends of the bow are CRES_W apart and its front is at p + a little
	var mid: float = d.angle()
	var half: float = asin(clampf(CRES_W * 0.5 / rad, 0.0, 1.0))
	var cv: CanvasItem = _cv if _cv != null else self   # (the shot layer while the shots are drawn, else the fight itself)
	cv.draw_arc(c, rad, mid - half, mid + half, 28, Color(1.0, 0.27, 0.78, 0.3 * a), 9.0, true)
	cv.draw_arc(c, rad, mid - half, mid + half, 28, Color(0.72, 0.36, 1.0, 0.95 * a), 4.0, true)
	cv.draw_arc(c, rad, mid - half * 0.94, mid + half * 0.94, 28, Color(1.0, 0.93, 1.0, a), 1.5, true)

# what shows while a signature move builds and runs (called from _draw_boss_warn)
func _draw_boss_sig(e: Dictionary, col: Color) -> void:
	var sg: Dictionary = e.sig
	var hs := _boss_hands(e)
	var k: float = 1.0 - clampf(float(sg.t) / maxf(float(sg.max), 0.01), 0.0, 1.0)
	var hot := col.lerp(Color.WHITE, 0.5)
	match String(sg.kind):
		"slash":
			if hs.is_empty():
				return
			var from: Vector2 = hs[int(sg.side) % hs.size()]
			var to := Vector2(clampf(float(sg.cx), CRES_W * 0.4, FIELD_W - CRES_W * 0.4), soldier_pos.y)
			if not _bfx_charge(from, k, col, 70.0):
				draw_circle(from, 7.0 + 9.0 * k, Color(col, 0.25 + 0.3 * k))
				draw_circle(from, 3.0 + 3.0 * k, Color(hot, 0.9))
			draw_line(from, to, Color(col, 0.12 + 0.2 * k), 1.0, true)
			_draw_crescent(to, (to - from).normalized(), 0.12 + 0.3 * k)   # a ghost of it where it is going
		"spiral":
			if not hs.is_empty() and not _bfx_charge(hs[int(sg.i) % hs.size()], 0.7, col, 50.0):
				draw_circle(hs[int(sg.i) % hs.size()], 9.0, Color(hot, 0.7))
		"spokes":
			for i in hs.size():   # lightning running round the ring before it fires
				var a0: Vector2 = hs[i]
				var b0: Vector2 = hs[(i + 1) % hs.size()]
				var jit: float = 5.0 * (1.0 if fmod(time_alive * 18.0 + float(i), 2.0) < 1.0 else -1.0)
				var mid2: Vector2 = (a0 + b0) * 0.5 + (b0 - a0).orthogonal().normalized() * jit
				draw_polyline(PackedVector2Array([a0, mid2, b0]), Color(hot, 0.35 + 0.55 * k), 1.6, true)
				if not _bfx_charge(a0, k, col, 40.0):
					draw_circle(a0, 4.0 + 4.0 * k, Color(col, 0.5))
		"sweep":
			for h in hs:
				if not _bfx_charge(h, k, col, 52.0):
					draw_circle(h, 6.0 + 5.0 * k, Color(col, 0.3 + 0.3 * k))
		"pincer":
			var wide: bool = int(sg.left) == 2
			for i in mini(hs.size(), 2):
				var tgt: Vector2 = soldier_pos + Vector2((-46.0 if i == 0 else 46.0) if wide else 0.0, 0.0)
				if not _bfx_charge(hs[i], k, col, 48.0):
					draw_circle(hs[i], 5.0 + 5.0 * k, Color(col, 0.35 + 0.3 * k))
				draw_line(hs[i], tgt, Color(col, 0.15 + 0.3 * k), 1.0, true)
				draw_arc(tgt, 16.0 - 8.0 * k, 0.0, TAU, 20, Color(hot, 0.4 + 0.5 * k), 1.4, true)
		"beam":
			var o: Vector2 = _beam_eye(e)
			if float(sg.sweep) < 0.0:   # the thin line where it will start, growing harder
				var d0: Vector2 = Vector2.DOWN.rotated(-BEAM_SIG_ARC * float(sg.dir))
				draw_line(o, o + d0 * 1200.0, Color(col, 0.2 + 0.5 * k), 1.2 + 1.2 * k, true)
				if not _bfx_charge(o, k, col, 76.0):
					draw_circle(o, 8.0 + 8.0 * k, Color(col, 0.3 + 0.3 * k))
			else:
				var d1: Vector2 = Vector2.DOWN.rotated(_beam_ang(sg))
				var fl: float = 1.0 + 0.12 * sin(time_alive * 50.0)
				if _bfx.has("deathbeam"):   # Luna s beam, laid end to end from the eye, and her flare on the eye
					_bfx_add({"k": "beam", "pos": o, "dir": d1, "fl": fl})
					return
				draw_line(o, o + d1 * 1200.0, Color(col, 0.22), 22.0 * fl, true)
				draw_line(o, o + d1 * 1200.0, Color(col, 0.85), 9.0 * fl, true)
				draw_line(o, o + d1 * 1200.0, Color(1.0, 0.92, 0.94), 3.0, true)
				draw_circle(o, 15.0 * fl, Color(col, 0.6))
				draw_circle(o, 7.0, Color(1.0, 0.95, 0.96))

# ------------------------------------------------------------------ LUNA'S BOSS SHOTS (2026-11-27,
# LUNA-BRIEF-boss-shots.md, tools/cut_bossfx.gd -> fx/boss/): her painted light in place of the code
# shapes for the plasma ball, the crescent, the three family shots (arc, shard, laser), the glow that
# gathers before a boss fires, and the Sentinel s beam with the flare at its eye. They are LIGHT, so
# they go on the additive layer (_fx): the drawing code of the fight notes what to draw (_bfx_add)
# and _draw_bossfx, called from _draw_fx, draws the notes. A picture that is missing leaves its code
# shape in place (every _bfx_* helper answers false then). Loaded in _ready, never inside a draw.
const BFX_NAMES := ["orb_0", "orb_1", "orb_2", "orb_3", "charge_0", "charge_1", "charge_2", "charge_3", "arc", "shard", "laser", "crescent", "deathbeam", "deathbeam_eye", "thorn_wall_seg", "thorn_wall_end"]
const BFX_TIP := {"arc": 0.953, "shard": 0.943, "laser": 0.949}   # where the hot tip sits down the cut picture (the front is at the bottom)
const BFX_LEN := {"arc": 40.0, "shard": 40.0, "laser": 38.0}       # an ordinary shot's length on screen; a boss's is half as long again
var _bfx := {}
var _bfx_q: Array = []
var _bfx_stamp := -1

func _bfx_load() -> void:
	for n in BFX_NAMES:
		if ResourceLoader.exists("res://fx/boss/%s.png" % n):
			_bfx[n] = load("res://fx/boss/%s.png" % n)

func _bfx_add(item: Dictionary) -> void:
	var f: int = Engine.get_process_frames()
	if f != _bfx_stamp:   # a new frame of the fight: the old notes go
		_bfx_q.clear()
		_bfx_stamp = f
	_bfx_q.append(item)

# one of the three family shots, flying; false = no picture, draw the code shape
func _bfx_shot(name: String, eb: Dictionary) -> bool:
	if not _bfx.has(name):
		return false
	_bfx_add({"k": "shot", "n": name, "pos": eb.pos, "dir": Vector2(eb.vel).normalized(), "len": float(BFX_LEN[name]) * (1.5 if eb.get("boss", false) else 1.0)})
	return true

# the glow that gathers where a shot will leave (k 0 -> 1 as it builds), in the boss s colour
func _bfx_charge(p: Vector2, k: float, col: Color, size: float) -> bool:
	if not _bfx.has("charge_0"):
		return false
	_bfx_add({"k": "charge", "pos": p, "t": clampf(k, 0.0, 1.0), "col": col, "size": size})
	return true

func _draw_bossfx() -> void:
	if _bfx_q.is_empty():
		return
	if Engine.get_process_frames() - _bfx_stamp > 1:   # the fight has stopped drawing them
		_bfx_q.clear()
		return
	var tick: int = int(time_alive * 12.0)
	for it in _bfx_q:
		match String(it.k):
			"shot":
				var st: Texture2D = _bfx[String(it.n)]
				var sh: float = float(it.len) * 1.12
				var sw: float = sh * st.get_width() / st.get_height()
				_fx.draw_set_transform(Vector2(it.pos) + Vector2(it.dir) * 7.0, Vector2(it.dir).angle() - PI * 0.5, Vector2.ONE)
				_fx.draw_texture_rect(st, Rect2(-sw * 0.5, -sh * float(BFX_TIP[String(it.n)]), sw, sh), false)
				_fx.draw_texture_rect(st, Rect2(-sw * 0.5, -sh * float(BFX_TIP[String(it.n)]), sw, sh), false, Color(1, 1, 1, 0.6))   # twice: a thin shot must read over a bright sky
			"orb":
				var ot: Texture2D = _bfx["orb_%d" % ((tick + int(float(it.ph) * 3.0)) % 4)]
				var os: float = float(it.r) * 4.2   # her ball is 300 of its 512 square: drawn a little over the size that hits, so her forks can be seen
				_fx.draw_set_transform(Vector2(it.pos), float(it.ph), Vector2.ONE)
				_fx.draw_texture_rect(ot, Rect2(-os * 0.5, -os * 0.5, os, os), false, Color(1, 1, 1, float(it.a)))
			"cres":
				var ct: Texture2D = _bfx["crescent"]
				var cw: float = CRES_W / 0.88   # her tips are 900 apart on the 1024 picture
				var chh: float = cw * ct.get_height() / ct.get_width()
				_fx.draw_set_transform(Vector2(it.pos) + Vector2(it.dir) * 13.0, Vector2(it.dir).angle() - PI * 0.5, Vector2.ONE)
				_fx.draw_texture_rect(ct, Rect2(-cw * 0.5, -chh * 0.8, cw, chh), false, Color(1, 1, 1, float(it.a)))   # the front of the bow is 0.8 down her picture
				if float(it.a) > 0.9:
					_fx.draw_texture_rect(ct, Rect2(-cw * 0.5, -chh * 0.8, cw, chh), false, Color(1, 1, 1, 0.5))
			"charge":
				var f4: float = float(it.t) * 3.0
				var fi: int = clampi(int(f4), 0, 2)
				var cs: float = float(it.size)
				var cc: Color = Color(it.col).lerp(Color.WHITE, 0.35)
				_fx.draw_set_transform(Vector2(it.pos), 0.0, Vector2.ONE)
				_fx.draw_texture_rect(_bfx["charge_%d" % fi], Rect2(-cs * 0.5, -cs * 0.5, cs, cs), false, Color(cc, 1.0 - (f4 - float(fi))))
				_fx.draw_texture_rect(_bfx["charge_%d" % (fi + 1)], Rect2(-cs * 0.5, -cs * 0.5, cs, cs), false, Color(cc, f4 - float(fi)))
			"beam":
				var bt: Texture2D = _bfx["deathbeam"]
				var bk: float = float(it.get("w", 1.0))   # (SET-PIECES: the firing line's beams are thinner and tinted)
				var bc: Color = it.get("col", Color.WHITE)
				var bw: float = 40.0 * float(it.fl) * bk
				var seg: float = 40.0 * bk * bt.get_height() / bt.get_width()
				var off: float = fmod(time_alive * 520.0, seg)   # the light runs outward from the eye
				_fx.draw_set_transform(Vector2(it.pos), Vector2(it.dir).angle() - PI * 0.5, Vector2.ONE)
				var th: float = bt.get_height()
				_fx.draw_texture_rect_region(bt, Rect2(-bw * 0.5, 0.0, bw, off), Rect2(0.0, th * (1.0 - off / seg), bt.get_width(), th * off / seg), bc)
				var by: float = off
				while by < 1200.0:
					_fx.draw_texture_rect(bt, Rect2(-bw * 0.5, by, bw, seg), false, bc)
					by += seg
				if _bfx.has("deathbeam_eye"):
					var es: float = 84.0 * float(it.fl) * bk
					_fx.draw_set_transform(Vector2(it.pos), time_alive * 0.6, Vector2.ONE)
					_fx.draw_texture_rect(_bfx["deathbeam_eye"], Rect2(-es * 0.5, -es * 0.5, es, es), false, bc)
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# a ball of plasma (the Stormheart's): a white-hot middle in a yellow shell, forks of lightning crawling
# over it and jumping off. Luna s painted ball when it is there (fx/boss/orb_0..3, on the light layer);
# the code shape below is the fallback
func _draw_orb(p: Vector2, r: float, ph: float, a: float) -> void:
	if _bfx.has("orb_0"):
		_bfx_add({"k": "orb", "pos": p, "r": r, "ph": ph, "a": a})
		return
	var cv: CanvasItem = _cv if _cv != null else self   # (the shot layer while the shots are drawn, else the fight itself)
	cv.draw_circle(p, r * 1.7, Color(1.0, 0.91, 0.23, 0.12 * a))
	cv.draw_circle(p, r * 1.25, Color(1.0, 0.91, 0.23, 0.22 * a))
	cv.draw_circle(p, r, Color(1.0, 0.86, 0.2, 0.95 * a))
	cv.draw_circle(p, r * 0.68, Color(1.0, 0.97, 0.72, a))
	cv.draw_circle(p, r * 0.36, Color(1, 1, 1, a))
	cv.draw_arc(p, r, 0.0, TAU, 28, Color(1.0, 0.99, 0.9, 0.9 * a), 1.2, true)
	var step: float = floorf(time_alive * 16.0)
	for i in 4:   # forks: each a three-point kink that jumps to a new place sixteen times a second
		var h: float = fposmod(sin((step + float(i) * 7.3 + ph) * 12.9898) * 43758.5453, 1.0)
		var ang: float = h * TAU
		var d := Vector2(cos(ang), sin(ang))
		var n := Vector2(-d.y, d.x)
		var p0: Vector2 = p + d * r * 0.5
		var pts := PackedVector2Array([p0, p0 + d * r * 0.55 + n * r * 0.3 * (1.0 if i % 2 == 0 else -1.0), p0 + d * r * (1.0 + 0.5 * h)])
		cv.draw_polyline(pts, Color(1.0, 0.99, 0.85, 0.9 * a), 1.3, true)

# her mouth lights before an attack: a ring closing on it, green before poison. The target mark: a thin
# ring closing on the hero (or on the dome) and a thin line from her, in her own colour; no words.
func _draw_boss_warn(e: Dictionary, _size: float) -> void:
	if not e.get("arrived", false) or e.has("dying") or float(e.get("laying", 0.0)) > 0.0:
		return
	var col := _boss_col(String(e.type))
	if e.has("sig"):
		_draw_boss_sig(e, col)
		return
	if e.has("charge"):   # the balls growing in his claws (the ones not thrown yet)
		var ch: Dictionary = e.charge
		var hs := _boss_hands(e)
		var grown: float = (1.0 - clampf(float(ch.t) / float(ch.max), 0.0, 1.0)) if int(ch.left) == int(ch.n) else 1.0
		var thrown: int = int(ch.n) - int(ch.left)
		for i in mini(hs.size(), 2):
			if i >= thrown:
				_draw_orb(hs[i], ORB_R * (0.25 + 0.75 * grown), float(e.ph) + float(i) * 2.0, 0.5 + 0.5 * grown)
		return
	var m := _boss_mouth(e)
	if e.has("lock"):
		var lk: Dictionary = e.lock
		var follow: bool = float(lk.t) > 0.0
		var k: float = 1.0 - clampf(float(lk.t) / maxf(float(lk.max), 0.01), 0.0, 1.0)   # 0 -> 1 while it follows
		var at: Vector2 = lk.at
		var hot := col.lerp(Color.WHITE, 0.0 if follow else 0.6)
		var a: float = (0.45 + 0.4 * k) if follow else 1.0
		draw_line(m, at, Color(hot, (0.22 + 0.3 * k) if follow else 0.7), 1.0 if follow else 1.6, true)
		draw_arc(at, 46.0 - 24.0 * k, 0.0, TAU, 36, Color(hot, a), 1.6, true)   # the ring closes on him
		draw_arc(at, 9.0, 0.0, TAU, 20, Color(hot, a), 1.4, true)
		for i in 4:   # four ticks, turning while it follows, square once it has stopped
			var ta: float = (time_alive * 2.5 if follow else 0.0) + i * PI * 0.5
			var d := Vector2(cos(ta), sin(ta))
			draw_line(at + d * (14.0 if follow else 12.0), at + d * (24.0 if follow else 28.0), Color(hot, a), 1.6, true)
		if not _bfx_charge(m, k if follow else 1.0, col, 56.0):
			draw_circle(m, 8.0 + 5.0 * k, Color(col, 0.2 + 0.25 * k))
		return
	if int(e.get("atk_left", 0)) > 0:
		return
	var t: float = float(e.get("atk_t", 9.0))
	if t > HM_WARN or t <= 0.0:
		return
	var k2: float = 1.0 - t / HM_WARN
	var seq: Array = _boss_round(e)   # (ENEMY STYLES: the crane Queen her own round)
	var nxt: String = seq[int(e.get("atk_n", 0)) % seq.size()]
	if nxt == "aim" or nxt == "base":
		return   # the mark is its own warning
	var wcol := Color(0.5, 1.0, 0.35) if (nxt == "special" and e.type == "hive_mother") else col
	if _bfx_charge(m, k2, wcol, 64.0):   # Luna s gathering glow in place of the closing ring
		return
	draw_circle(m, 10.0 + 6.0 * k2, Color(wcol, 0.18 + 0.2 * k2))
	draw_arc(m, 34.0 - 22.0 * k2, 0.0, TAU, 28, Color(wcol, 0.35 + 0.5 * k2), 2.0, true)

func _update_poison(delta: float) -> void:
	if _poison_t <= 0.0:
		return
	_poison_t -= delta
	var loss: float = minf(pilot_hp_max * POISON_DPS * delta, maxf(pilot_hp - 1.0, 0.0))
	if loss > 0.0:
		pilot_hp -= loss
		_hp_lost += loss
		_took_damage = true

# poisoned: a green haze round the hero with bubbles rising, and the seconds left
func _draw_poison() -> void:
	if _poison_t <= 0.0:
		return
	var a: float = clampf(_poison_t / 0.5, 0.0, 1.0)
	var pulse: float = 0.5 + 0.5 * sin(time_alive * 6.0)
	Backdrop.dot(self, soldier_pos, 26.0 + 3.0 * pulse, Color(0.4, 1.0, 0.3, 0.12 * a))
	draw_arc(soldier_pos, 27.0 + 3.0 * pulse, 0.0, TAU, 28, Color(0.55, 1.0, 0.4, 0.55 * a), 1.5, true)
	for i in 4:
		var ph: float = fmod(time_alive * 0.9 + float(i) * 0.25, 1.0)
		Backdrop.dot(self, soldier_pos + Vector2(sin(float(i) * 2.4 + time_alive) * 18.0, 14.0 - 44.0 * ph), 2.6 * (1.0 - ph), Color(0.6, 1.0, 0.45, 0.8 * (1.0 - ph) * a))
	draw_string(hud_font, soldier_pos + Vector2(-30.0, 46.0), "POISON %ds" % ceili(_poison_t), HORIZONTAL_ALIGNMENT_CENTER, 60.0, 10, Color(0.6, 1.0, 0.45, a))

func _dbg_boss_attack() -> void:
	for e in enemies:
		if e.type == "hive_mother":
			e.arrived = true
			e.atk_t = 0.01

# ------------------------------------------------------------------ BOSS ENTRANCE AND DEFEAT (Rudy 2026-11-25:
# "make sure the bosses are actual bosses ... they are a challenge ... an animation of them when they
# first come in"). Everything about a boss as an EVENT lives in this block: what the test player
# measures (stat_boss), the entrance of a planet boss, the little introduction of a mini-boss, the
# defeat, and the one-time boss trophy.

# THE MEASURE (tools/balance_sim.gd prints it): how long the boss itself was in the fight (from the
# moment it could be hurt), and what the hero and the base lost in that time.
var stat_boss := {}

func _boss_stat(e: Dictionary, delta: float) -> void:
	if not e.get("arrived", false) or bool(stat_boss.get("dead", false)) and int(stat_boss.get("eid", -1)) == int(e.id):
		return
	if int(stat_boss.get("eid", -1)) != int(e.id):
		stat_boss = {"eid": int(e.id), "id": String(e.type), "mini": bool(e.get("mini", false)), "secs": 0.0, "hero": 0.0, "base": 0.0, "dead": false,
			"hp_was": pilot_hp, "base_was": shield + hull, "min_hp": pilot_hp / maxf(pilot_hp_max, 1.0), "min_shield": shield / maxf(shield_max, 1.0), "weak": 0.0}
	stat_boss.secs = float(stat_boss.secs) + delta
	if pilot_hp < float(stat_boss.hp_was):
		stat_boss.hero = float(stat_boss.hero) + float(stat_boss.hp_was) - pilot_hp
	stat_boss.hp_was = pilot_hp
	if shield + hull < float(stat_boss.base_was):
		stat_boss.base = float(stat_boss.base) + float(stat_boss.base_was) - (shield + hull)
	stat_boss.base_was = shield + hull
	stat_boss.min_hp = minf(float(stat_boss.min_hp), pilot_hp / maxf(pilot_hp_max, 1.0))
	stat_boss.min_shield = minf(float(stat_boss.min_shield), shield / maxf(shield_max, 1.0))
	if _boss_weak(e):
		stat_boss.weak = float(stat_boss.weak) + delta   # seconds its weak point stood open
	if float(e.hp) <= 0.0:
		stat_boss.dead = true


static var BOSS_LAY := 1.0      # how long between broods, against the old pace (a dial for the simulator: SIM_BOSS_LAY; above 1 = rarer)

# HOW TOUGH THE BOSS OF A BOSS STAGE IS (every 5th stage). Measured 2026-11-25 with the fair test kit:
# at the old BOSS_HP 3.4 the planet bosses went down in 1 to 9 seconds and the mini-bosses in 1 to 4,
# because the hero ends a stage with a dozen cards and two or three evolutions. On a boss stage the
# boss now has BOSS_STAGE_HP times its listed health, times BOSS_CURVE for the stage (the hero's
# end-of-stage firepower grows faster than bug health does), and the planet boss BOSS_WALL on top.
# A young boss in the middle of an ordinary stage, in Horde and in Boss Rush keeps the old BOSS_HP:
# how hard an ordinary stage is stays the owner's dial.
static var BOSS_STAGE_HP := 25.0   # (a dial for the simulator: SIM_BOSS_STAGE_HP)
const BOSS_CURVE := [[1, 0.8], [5, 0.8], [10, 0.95], [20, 2.3], [30, 2.55], [40, 3.8], [50, 3.6], [60, 3.4]]

# THE PLANET BOSSES (stage 10, 20 .. 60) PRESS HARDER (difficulty sweep, 2026-12-01: they were won 9 times in 9;
# the owner wants a real chance of losing at the first try): they attack BOSS_PLANET_ATK times as often and the
# time between their broods is multiplied by BOSS_PLANET_LAY. The young bosses of stage 5, 15 .. are not touched.
# BOSS_FIRST_HP: the health of the stage 10 boss alone (the first boss is the game's first lesson).
static var BOSS_PLANET_ATK := 2.0   # (SIM_BOSS_PLANET_ATK)
static var BOSS_PLANET_LAY := 0.6   # (SIM_BOSS_PLANET_LAY)
static var BOSS_FIRST_HP := 1.4      # (SIM_BOSS_FIRST_HP) was 2.75: the stage 10 boss took 4 min and the base fell in 7 of 8 (difficulty pass 2)
static var BOSS_PLANET_HP := 1.75    # their health on top of BOSS_WALL, in a campaign boss stage only: the Expedition, Boss Rush and Horde keep their own numbers (SIM_BOSS_PLANET_HP)

# EACH PLANET BOSS HER OWN NUMBERS (REVIEW-difficulty-final.md, "Bosses against different builds"): by stage,
# [attacks, time between broods, health] as multipliers on the three dials above. 1 = the dial as it is.
static var BOSS_TUNE := {20: [1.3, 0.75, 0.85], 30: [1.3, 0.6, 0.75], 40: [1.3, 0.6, 0.65], 50: [1.5, 0.6, 1.15], 60: [1.15, 0.6, 1.15]}   # difficulty pass 2, round 2: 20 hp 0.65 -> 0.85 (under-levelled AUTO won 13 of 32 at 0.65), 50 hp 0.75 -> 1.15 (won 23 of 24 by hand; the 50 -> 60 boss step was 2.1x, now 1.37x) (was 20 [1.3,0.75,1.35] 30 [1.5,0.6,1.35] 40 [..,1.0] 50 [..,1.2] 60 [..,1.0]: 3-5 minute bosses)   # (SIM_BOSS_TUNE="20:1,0.8,1.3;40:..")
static var CRES_DMG := 0.85      # what the Monolith's crescent takes, against an ordinary boss shot (SIM_CRES_DMG)
static var CROWD_BOSS := 1.0    # the crowd of a planet boss stage (20 .. 60), against an ordinary stage (SIM_CROWD_BOSS)

func _planet_boss(v: float, i: int) -> float:
	return v * float(BOSS_TUNE.get(stage, [1.0, 1.0, 1.0])[i]) if stage % 10 == 0 and _boss_stage_fight() else 1.0

func _boss_stage_fight() -> bool:
	return StageData.boss_kind(stage) != "" and not horde and not boss_rush and not _preview and (not _is_trial() or bounty != "")

func _boss_hp() -> float:
	if run_mode:   # an Expedition: how long its bosses live is the run's dial (Runs.boss_life: champion, young boss, last boss)
		return BOSS_HP * Runs.boss_life(_run, _run_kind())
	if not _boss_stage_fight():
		return BOSS_HP
	var f: float = float(BOSS_CURVE[BOSS_CURVE.size() - 1][1])
	for i in BOSS_CURVE.size() - 1:
		if stage <= int(BOSS_CURVE[i + 1][0]):
			f = lerpf(float(BOSS_CURVE[i][1]), float(BOSS_CURVE[i + 1][1]), clampf(float(stage - int(BOSS_CURVE[i][0])) / float(int(BOSS_CURVE[i + 1][0]) - int(BOSS_CURVE[i][0])), 0.0, 1.0))
			break
	return BOSS_STAGE_HP * f * (BOSS_FIRST_HP if stage == 10 and not elite else 1.0) * _planet_boss(BOSS_PLANET_HP, 2)

# A boss shot aimed at the HERO that misses him dies on the force field without hurting the base
# (measured: with every missed shot of a fan landing on the dome, the Hive Mother alone took the whole
# shield in a minute while the hero was never touched). Only a volley she AIMED at the base hurts it.
func _boss_shots_fizzle() -> void:
	var centre := Vector2(FIELD_W * 0.5, BASE_Y)
	var keep: Array = []
	for eb in enemy_bullets:
		if eb.get("boss", false) and not eb.get("base", false) and Backdrop.inside_field(centre, DOME_RX + 22.0, DOME_RY + 22.0, eb.pos) and float(eb.pos.y) > soldier_pos.y + 16.0:   # (only once it is past him: a hero sitting on the dome is not out of her reach)
			_burst(eb.pos, 5.0, Color(0.18, 0.9, 1.0), 3)
			continue
		keep.append(eb)
	enemy_bullets = keep

# THE BOSS MOVE (the "boss" arm of _update_enemies): she comes down, sways over the field, launches
# kamikazes when angry, attacks between broods (_boss_attack) and lays / releases her brood.
func _boss_move(e: Dictionary, def: Dictionary, delta: float, live: Array) -> void:
	_boss_shots_fizzle()
	if e.has("dying"):
		return   # going down (_boss_defeat_step): she does nothing more
	if e.has("enter"):
		_boss_enter_step(e, delta)
		return
	var enraged: bool = e.hp < e.hp_max * 0.5
	var hover_y := 210.0 + (80.0 if enraged else 0.0) + (THORN_HOVER_DROP if e.type == "thornwing" else 0.0)   # (the Thornwing: a little lower, so its long tail stays clear of the boss bar)
	if e.pos.y < hover_y:
		e.pos.y += e.speed * delta
	else:
		if not e.get("arrived", false):
			e.arrived = true   # settled on screen: only now can she be hurt (Rudy, dev163)
			Sfx.play("boss")   # (it used to play again on every frame she hovered)
		if e.type == "queen" and _style_on("crane"):   # ENEMY STYLES: the Salvage Queen is a crane on a rail (the Scrap block), no sway
			_crane_step(e, def, enraged, delta, live)
		else:
			_boss_sway(e, enraged, delta)
	if e.type == "thornwing":   # the Hive's mini-boss: no brood, no Divers; it only attacks (THORNWING block)
		if e.get("arrived", false):
			_boss_attack(e, delta)
		return
	# angry: now and then she launches a Diver from her back (the crane Queen: a pair at every other stop instead)
	if enraged and e.pos.y >= 160.0 and not (e.type == "queen" and _style_on("crane")):
		e.launch_t = float(e.get("launch_t", 2.0)) - delta
		if e.launch_t <= 0.0:
			e.launch_t = float(def.launch_every)
			var d := _make_enemy(String(def.get("launches", "diver")), e.pos + Vector2(rng.randf_range(-30.0, 30.0), -10.0))   # the Queen launches Darts
			d.lock_y = (e.pos.y + 60.0) / FIELD_H
			live.append(d)
			_burst(e.pos, 16.0, Color(1.0, 0.75, 0.3), 6)
	_boss_brood(e, def, delta, live)

# a boss's side to side sway (all but the crane Queen)
func _boss_sway(e: Dictionary, enraged: bool, delta: float) -> void:
	var want_x: float = FIELD_W * 0.5 + sin(e.t * (0.8 if enraged else 0.5)) * (FIELD_W * 0.28)
	if e.has("side"):   # one of a Boss Rush pair: it keeps to its own half of the sky
		want_x = FIELD_W * (0.5 + 0.24 * float(e.side)) + sin(e.t * (0.8 if enraged else 0.5) + float(e.side)) * (FIELD_W * 0.13)
	if enraged and absf(soldier_pos.x - e.pos.x) < 60.0:
		want_x += 120.0 * (1.0 if e.pos.x < FIELD_W * 0.5 else -1.0)
	e.pos.x = lerpf(e.pos.x, want_x, delta * (1.5 if enraged else 0.9))

# her attacks and her brood (the rest of the boss move)
func _boss_brood(e: Dictionary, def: Dictionary, delta: float, live: Array) -> void:
	if e.get("arrived", false):   # every boss shoots as well as hatches now (the Hive Mother since dev265)
		_boss_attack(e, delta)
	if e.laying > 0.0:
		e.laying -= delta
	else:
		e.lay_t -= delta
		if e.lay_t <= 0.0 and e.pos.y >= 160.0 and _crane_stopped(e) and not e.has("lock") and not e.has("sig") and not e.has("charge") and int(e.get("atk_left", 0)) <= 0:   # (never in the middle of her own move: a beam, slash, spiral or the Stormheart's throw froze half done and came back with no warning; ENEMY STYLES: the crane Queen opens her hold only at a stop)
			e.lay_t = float(def.lay_every) * BOSS_LAY * _planet_boss(BOSS_PLANET_LAY, 1) * (0.66 if e.hp < e.hp_max * 0.5 else 1.0)
			e.laying = 3.0
			e.hatched = false
	if e.laying > 0.0 and e.laying < 2.2 and not e.get("hatched", false):
		# the sac bursts: scouts crawl out of it, unfold, then fly; the Salvage Queen's
		# hold opens and Mites fly out of it instead
		e.hatched = true
		var brood: String = String(def.get("spawns", "scout"))
		var n_brood: int = 4 if e.hp < e.hp_max * 0.5 else 3
		if brood == "scout" and _clutch_drop(e, n_brood, live):   # ENEMY STYLES: the Hive Mother's brood comes down in a clutch to shoot
			n_brood = 0
		for k in n_brood:
			if brood == "scout":
				live.append(_hatchling(Vector2(e.pos), k))
			else:
				var pours: bool = String(StageData.ENEMIES[brood].move) == "spore"   # the Smelter pours Hot Coals from its mouth, downward
				var m := _make_enemy(brood, e.pos + (Vector2(float(k - 1) * 26.0, 46.0) if pours else Vector2(float(k - 1) * 30.0, -54.0)))
				m.state = "hatch"
				m.vel = Vector2(float(k - 1) * 60.0, 30.0) if pours else Vector2(float(k - 1) * 50.0, -60.0)
				live.append(m)
		var bcol := (Color(1.0, 0.55, 0.15) if StageData.MAGMA.has(brood) else (Color(1.0, 0.27, 0.78) if StageData.CRYSTAL.has(brood) else (Color(1.0, 0.9, 0.3) if StageData.PLASMA.has(brood) else (Color(1.0, 0.2, 0.28) if StageData.SENTINEL.has(brood) else Color(0.3, 0.9, 1.0))))) if brood != "scout" else Color(0.71, 0.55, 1.0)
		_burst(e.pos + Vector2(0, -58), 40.0, bcol, 22)   # the sacs on her back burst / the hold doors fly open
		_fx_add("nova", e.pos + Vector2(0, -58), 60.0, 0.5, 0.0, 1.8, Color(bcol, 0.9))
		_float_text(e.pos + Vector2(0, -110), ("POURING!" if (brood == "coal" or brood == "shardling" or brood == "static") else ("ERUPTING!" if brood == "cinder" else "RELEASING!")) if brood != "scout" else "HATCHING!", bcol.lightened(0.3), true)
		shake = maxf(shake, 0.35)

# BOSS ESCORTS (Rudy approved 2026-12-03; REVIEW-escorts.md). While the boss of a campaign boss stage (a
# planet boss or a mini-boss) or an Expedition boss is up, small groups of HER planet's own regular bugs fly
# in from the sides as flankers and hunt the HERO: they hang above him, lock on (the Diver's red line) and
# dive at him; a dive that lands hurts him and the bug bursts on him (no drop). Shot down they drop XP and
# coins like any bug, so a level-up and a card pick can come in the middle of a boss fight (the pick flow is
# the usual one; none while a planet boss is going down). Not in Boss Rush, Horde or the Try window, and
# no new text on the fight screen. The numbers are a first guess, NOT tuned (balance comes later):
static var ESCORTS: bool = OS.get_environment("SIM_ESCORTS") != "0"   # (SIM_ESCORTS=0: off, for a before/after)
const ESCORT_FIRST := 6.0          # s after she has arrived before the first group
const ESCORT_EVERY := [10.0, 15.0] # s between groups (random in this span)
const ESCORT_HALF := 0.7           # the wait x this below half her health
const ESCORT_QUARTER := 0.5        # and x this below a quarter
const ESCORT_N := [2, 4]           # bugs a group
const ESCORT_CAP := 8              # never more escorts alive at once
const ESCORT_HIVE_N := 0.5         # the Hive Mother already hatches Scouts: her groups x this (at least 1)
const ESCORT_HIVE_EVERY := 1.5     # and her wait x this
const ESCORT_DIVER := 0.35         # chance a group is the family's divers rather than its small flyers
const ESCORT_SHOOTER := 0.3        # chance the last bug of a group of 3-4 is the family's shooter (it spits as usual)
const ESCORT_WAIT := [1.0, 2.2]    # s a hunter hangs above him before it locks on
const ESCORT_LOCK := 0.55          # s of the lock-on line before the dive
const ESCORT_ABOVE := 170.0        # px above him where a hunter hangs
const ESCORT_DIVE := 3.2           # dive speed, in its cruising speeds
const ESCORT_HIT := 0.8            # a dive that lands, in Spitter globs (GOO_DMG)
var _esc_t := -1.0                 # time to the next group
var _esc_boss := -1                # the boss that clock belongs to
var esc_sent := 0                  # (the test player counts them)
var esc_hits := 0
var esc_killed := 0
var esc_picks := 0

# once a frame, before the bugs move (_update_enemies): a group due? (no allocation unless one is sent)
func _escort_tick(delta: float) -> void:
	if not ESCORTS or _boss_falling or _preview or horde or boss_rush or not ((run_mode and _run_kind() == "boss") or _boss_stage_fight()):   # (an Expedition: its boss stop only, not a Champion)
		return
	var bi := -1   # (the boss by index: no new Dictionary every frame)
	var n_esc := 0
	for i in enemies.size():
		var e: Dictionary = enemies[i]
		if e.has("escort"):
			n_esc += 1
		elif bi < 0 and _is_boss(e) and e.get("arrived", false) and not e.has("dying") and not e.has("enter") and float(e.hp) > 0.0:
			bi = i
	if bi < 0:
		return
	var boss: Dictionary = enemies[bi]
	if int(boss.id) != _esc_boss:
		_esc_boss = int(boss.id)
		_esc_t = ESCORT_FIRST
	var hive: bool = String(boss.type) == "hive_mother"
	var frac: float = float(boss.hp) / maxf(float(boss.hp_max), 1.0)
	var pace: float = ESCORT_QUARTER if frac < 0.25 else (ESCORT_HALF if frac < 0.5 else 1.0)
	_esc_t -= delta / pace   # (the clock runs faster as she weakens: a wait already under way speeds up too)
	if _esc_t > 0.0:
		return
	_esc_t = rng.randf_range(float(ESCORT_EVERY[0]), float(ESCORT_EVERY[1])) * (ESCORT_HIVE_EVERY if hive else 1.0)
	var n: int = rng.randi_range(int(ESCORT_N[0]), int(ESCORT_N[1]))
	if hive:
		n = maxi(1, roundi(n * ESCORT_HIVE_N))
	n = mini(n, ESCORT_CAP - n_esc)
	if n > 0:
		_escort_group(_escort_family(String(boss.type)), n)

# the family a boss belongs to (StageData.FAMILY_BOSS); else the planet's
func _escort_family(boss_id: String) -> int:
	for f in StageData.FAMILY_BOSS.size():
		if (StageData.FAMILY_BOSS[f] as Array).has(boss_id):
			return f
	return int(StageData.family_mix(_cstage())[0])

func _escort_group(fam: int, n: int) -> void:
	var hunter: String = StageData.family_unit(fam, "diver" if rng.randf() < ESCORT_DIVER else "scout")
	var shooter: String = StageData.family_unit(fam, "spitter")
	var side: float = -1.0 if rng.randf() < 0.5 else 1.0
	for k in n:
		var id: String = shooter if (k == n - 1 and n >= 3 and rng.randf() < ESCORT_SHOOTER) else hunter
		if not StageData.ENEMIES.has(id):
			continue
		var e := _make_enemy(id, Vector2(-40.0, 120.0), true)
		e["escort"] = true
		var sd: float = side * (1.0 if k % 2 == 0 else -1.0)   # a pincer: in from both sides
		var hx: float = clampf(soldier_pos.x + rng.randf_range(-90.0, 90.0), 50.0, FIELD_W - 50.0)
		_flank_start(e, sd, rng.randf_range(110.0, 200.0), hx, 0.3 * floorf(k * 0.5))
		if id == hunter:
			e["esc"] = true
			e["esc_t"] = rng.randf_range(float(ESCORT_WAIT[0]), float(ESCORT_WAIT[1])) + 0.35 * float(k)
			e["esc_dx"] = (float(k) - float(n - 1) * 0.5) * 46.0
			var f: Dictionary = e.flank   # the curve ends above HIM, not at the usual line
			f.p2 = Vector2(hx, clampf(soldier_pos.y - ESCORT_ABOVE, 110.0, FIELD_H * 0.6))
			f.len = (Vector2(f.p0).distance_to(Vector2(f.p1)) + Vector2(f.p1).distance_to(Vector2(f.p2)) + Vector2(f.p0).distance_to(Vector2(f.p2))) * 0.5
		spawned.append(e)
		esc_sent += 1

# a boss is down: when no other boss is left alive, her escorts burst with her (they drop their gems, leave nothing
# behind). Only a planet boss's own burst cleared them before, so after a mini-boss or a young boss died her hunters
# hung above him for good, out of the dome check, and the stage did not end until each was hunted down (review 2026-12-04)
func _escorts_go_with(boss: Dictionary) -> void:
	for o in enemies:
		if o != boss and _is_boss(o) and float(o.hp) > 0.0 and not o.has("dying"):
			return
	for list in [enemies, spawned]:
		for o in list:
			if o.has("escort") and float(o.hp) > 0.0:
				o.hp = 0.0
				o["boom_kill"] = true

# a hunting escort's move (the "escort" arm of _update_enemies), after its flank curve
func _escort_step(e: Dictionary, delta: float) -> void:
	match String(e.state):
		"stop":   # ENEMY STYLES: a Stinger escort (the escort table of ENEMY-VARIETY-PLAN.md): two darts close in on a spot
			# ABOVE him (re-aimed in each stop, never mid-dart); only the third, after a wing-snap as long as the old
			# lock-on, goes for where he is at the snap, and it is no quicker to reach him than the old dive
			var third: bool = int(e.sting) <= 1
			if third:
				if float(e.stop_len) < STING_STOP + ESCORT_LOCK:
					e.stop_len = STING_STOP + ESCORT_LOCK
					e.snap = ESCORT_LOCK
				if not e.has("aimed") and float(e.t_state) + delta >= float(e.stop_len) - float(e.snap):
					e.target = Vector2(clampf(soldier_pos.x, 20.0, FIELD_W - 20.0), soldier_pos.y)
					e["aimed"] = true
			else:
				e.target = _sting_esc_spot()
			if _sting_twitch(e, delta):
				var spd: float = float(e.speed) * ESCORT_DIVE
				if third:
					spd = clampf(Vector2(e.target).distance_to(Vector2(e.pos)) * spd / ESCORT_ABOVE, 40.0, spd)
				_sting_go(e, spd, true)
		"aim":
			e.t_state = float(e.get("t_state", 0.0)) + delta
			e.pos.y += 6.0 * delta   # hangs in the air while it locks on
			if float(e.t_state) > ESCORT_LOCK:
				e.state = "dive"
				e.dive_v = (Vector2(e.target) - Vector2(e.pos)).normalized() * float(e.speed) * ESCORT_DIVE
		"dive":
			if int(e.get("sting", 0)) > 0:   # ENEMY STYLES: a Stinger closing in on the spot above him is harmless; it stops at the end of its dart
				if not _sting_leg_done(e):
					e.pos += Vector2(e.dive_v) * delta
				return
			var mis_on := true
			if e.has("mis"):   # ENEMY STYLES: a Scrap hunter flies its fixed curve from the side (it never steers)
				mis_on = _mis_step(e, delta)
			else:
				e.pos += Vector2(e.dive_v) * delta
			if not e.has("esc_miss") and Vector2(e.pos).distance_to(soldier_pos) < float(e.r) + 14.0:
				_hc_evaded = false
				if _hurt_pilot(GOO_DMG * ESCORT_HIT):
					e["esc_hit"] = true   # it bursts on him (_update_enemies drops it, nothing to collect)
					esc_hits += 1
					_burst(e.pos, 22.0, Color(1.0, 0.55, 0.3), 12)
					shake = maxf(shake, 0.35)
					return
				if _hc_evaded:
					e["esc_miss"] = true   # Evasive made this dive miss: it flies through him (one roll a dive, not one a frame)
			var tgt: Vector2 = e.target
			var past: bool = (not mis_on) if e.has("mis") else ((Vector2(e.pos) - tgt).dot(Vector2(e.dive_v)) > 0.0 and Vector2(e.pos).distance_to(tgt) > 40.0)   # (a curve: past its end)
			if past or e.pos.y > BASE_Y - 30.0 or e.pos.x < 16.0 or e.pos.x > FIELD_W - 16.0:
				e.state = "fly"   # missed: it climbs back above him and tries again
				e.esc_t = rng.randf_range(float(ESCORT_WAIT[0]), float(ESCORT_WAIT[1]))
				e.erase("target")
				e.erase("sting")
				e.erase("aimed")
				e.erase("esc_miss")
				for k in ["mis", "mi", "mdir", "mhold", "mv"]:
					e.erase(k)
		_:
			var want := Vector2(clampf(soldier_pos.x + float(e.esc_dx) + sin(e.t * 1.3 + float(e.ph)) * 40.0, 30.0, FIELD_W - 30.0),
				clampf(soldier_pos.y - ESCORT_ABOVE + sin(e.t * 2.1 + float(e.ph)) * 14.0, 100.0, FIELD_H * 0.62))
			e.pos = Vector2(e.pos).move_toward(want, float(e.speed) * 1.6 * delta)
			e.esc_t = float(e.esc_t) - delta
			if float(e.esc_t) <= 0.0 and e.pos.y < soldier_pos.y - 60.0:
				if _rush_of(e) == "darts":   # ENEMY STYLES: a Hive hunter comes as a Stinger (no red line)
					_sting_start(e)
					e.target = _sting_esc_spot()
				elif _rush_of(e) == "missile":   # ENEMY STYLES: a Scrap hunter comes as a Dart, on a curve from the side fixed now,
					# at where he is now (no lead); its flare and its whole way take as long as the old lock and dive did
					var at: Vector2 = Vector2(clampf(soldier_pos.x, 20.0, FIELD_W - 20.0), soldier_pos.y)
					var sd: float = 1.0 if at.x < 150.0 else (-1.0 if at.x > FIELD_W - 150.0 else (1.0 if float(e.pos.x) >= at.x else -1.0))
					var p1 := Vector2(clampf(at.x + sd * 150.0, 30.0, FIELD_W - 30.0), float(e.pos.y))
					_mis_path(e, Vector2(e.pos), p1, at, 50.0, ESCORT_LOCK + Vector2(e.pos).distance_to(at) / maxf(float(e.speed) * ESCORT_DIVE, 1.0))
					_ways_count("darts")
				else:
					e.state = "aim"
					e.t_state = 0.0
					e.target = Vector2(clampf(soldier_pos.x + _hero_v.x * 0.25, 20.0, FIELD_W - 20.0), soldier_pos.y)

# where an escort Stinger's first two darts close in: a spot above him (STING_ESC_SPOT of ESCORT_ABOVE)
func _sting_esc_spot() -> Vector2:
	return Vector2(clampf(soldier_pos.x, 20.0, FIELD_W - 20.0), clampf(soldier_pos.y - ESCORT_ABOVE * STING_ESC_SPOT, 100.0, FIELD_H * 0.7))

# THE ENTRANCE of a planet boss (every 10th stage). For BOSS_ENTER_T seconds the fight stops being
# ordinary: the bugs on the field scatter out of her way (they come back with the rest of the wave),
# every shot in the air is gone, the sky dims, she comes down slowly and larger than life while the
# screen trembles and the phone buzzes, warning stripes slide across top and bottom, her NAME shows
# once, and her health bar slides in and fills. She cannot be hurt until it is over (e.arrived), and
# nothing can hurt the hero meanwhile: nothing is left on the field to do it. A mini-boss or a young
# boss only gets a second of one stripe with its name; the fight goes on.
const BOSS_ENTER_T := 2.6
const BOSS_ENTER_FROM := -170.0
const BOSS_INTRO_T := 1.3
var _boss_ghosts: Array = []    # the bugs that scattered: {type, pos, vel, t0, ph} (a picture only, for a moment)

func _boss_planet(e: Dictionary) -> bool:
	return not e.get("mini", false) and (run_mode or StageData.boss_kind(stage) == "boss") and not horde and not boss_rush and not _preview

func _boss_arrives(e: Dictionary) -> void:
	e.erase("variant")
	e["shield_hp"] = 0.0
	if not _boss_planet(e):
		e["intro"] = true
		return
	e["enter"] = true
	e["bar_fill"] = 0.0
	e.pos = Vector2(FIELD_W * 0.5, BOSS_ENTER_FROM)
	_boss_bar_in = 0.0
	var keep: Array = []
	for o in enemies:
		if _is_boss(o) or o.type == "crate" or o.has("dummy"):
			keep.append(o)
			continue
		var odef: Dictionary = StageData.ENEMIES[o.type]
		if String(odef.move) != "spore" and String(odef.move) != "clutch":   # (a Hive Mother's clutch just pops, like a spore pod: it is part of a boss, not of the wave)
			var away: Vector2 = Vector2(-1.0 if o.pos.x < FIELD_W * 0.5 else 1.0, -0.45).normalized()
			_boss_ghosts.append({"type": String(o.type), "pos": Vector2(o.pos), "vel": away * rng.randf_range(520.0, 700.0), "t0": time_alive, "ph": float(o.ph)})
			if not o.has("runner") and not o.get("hatchling", false) and not o.has("rebuilt"):   # (a rebuilt Mite was not part of the wave either: ENEMY STYLES)
				wave_queue.append(String(o.type))   # it comes back with the rest of the wave
		_burst(o.pos, 8.0, _boss_col(String(e.type)), 3)
	enemies = keep
	for eb in enemy_bullets:
		_burst(eb.pos, 5.0, Color(1.0, 0.6, 0.9), 2)
	enemy_bullets.clear()
	_thorn_walls.clear()   # the Thornwing's walls go with the other shots (review fix)
	_strikes.clear()
	_spots.clear()   # SPOTTERS: a circle of a swept-away spotter landed during her entrance (review)
	_strike_cd = maxf(_strike_cd, BOSS_ENTER_T + 3.0)
	_lanes.clear()
	for i in _runner_due.size():
		_runner_due[i] = float(_runner_due[i]) + BOSS_ENTER_T + 1.5
	wave_spawn_t = maxf(wave_spawn_t, BOSS_ENTER_T + 0.4)
	shake = maxf(shake, 0.6)
	_buzz(120)

func _boss_enter_step(e: Dictionary, delta: float) -> void:
	if not _intro.is_empty() and String(_intro.get("id", "")) == String(e.type) and not e.has("card"):
		e["card"] = _intro   # the first-meeting card waits until she is in
		_intro = {}
	var k: float = clampf(float(e.t) / BOSS_ENTER_T, 0.0, 1.0)
	# she comes down 10 px PAST her place and settles back over the last quarter (motion pass 2026-12-02: she
	# used to stop dead); the landing (nova, shake, roar) hits at the bottom of that, as she lands
	if k < 0.75:
		e.pos = Vector2(FIELD_W * 0.5, lerpf(BOSS_ENTER_FROM, 220.0, 1.0 - pow(1.0 - k / 0.75, 2.2)))
	else:
		var ks: float = (k - 0.75) / 0.25
		e.pos = Vector2(FIELD_W * 0.5, lerpf(220.0, 210.0, ks * ks * (3.0 - 2.0 * ks)))
		if not e.has("landed"):
			e["landed"] = true
			Sfx.play("boss")
			shake = maxf(shake, 0.7)
			_buzz(90)
			_fx_add("nova", e.pos, 150.0, 0.5, 0.0, 2.4, Color(_boss_col(String(e.type)), 0.9))
			rings.append({"pos": Vector2(e.pos), "life": 0.6, "max": 0.6, "r": 300.0, "col": _boss_col(String(e.type))})
			_mx.dust(Vector2(e.pos), _boss_col(String(e.type)).lerp(Color.WHITE, 0.5))   # Luna s dust ring on the ground
	shake = maxf(shake, 0.42)   # a steady, gentle tremble
	if int(float(e.t) / 0.4) != int((float(e.t) - delta) / 0.4):
		_buzz(45)
	enemy_bullets.clear()
	_thorn_walls.clear()
	_spots.clear()
	wave_spawn_t = maxf(wave_spawn_t, 0.4)
	_boss_bar_in = smoothstep(0.5, 0.7, k)
	e.bar_fill = smoothstep(0.64, 0.96, k)
	if k >= 1.0:
		e.erase("enter")
		e.bar_fill = 1.0
		e.arrived = true
		_boss_bar_in = 1.0
		_boss_bar_hp = e.hp
		e.erase("landed")   # (the landing played at the bottom of the settle, above)
		if e.has("card"):
			_ann_intro(e.card)
			e.erase("card")

# how much bigger than usual she is drawn: larger than life coming in, a shudder going down
func _boss_grow(e: Dictionary) -> float:
	if e.has("enter"):
		return lerpf(1.42, 1.0, smoothstep(0.5, 1.0, clampf(float(e.t) / BOSS_ENTER_T, 0.0, 1.0)))
	if e.has("dying"):
		return 1.0 + 0.035 * sin(float(e.dying) * 55.0)
	return 1.0

# drawn just before the boss herself (under her, over the world). true = do not draw her at all.
func _boss_scene_draw(e: Dictionary) -> bool:
	if e.has("boom"):
		return true   # she has burst: only her pieces are left
	if not e.has("enter"):
		return false
	var k: float = clampf(float(e.t) / BOSS_ENTER_T, 0.0, 1.0)
	var env: float = smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.84, 1.0, k))
	var col := _boss_col(String(e.type))
	draw_rect(Rect2(0.0, -_safe_top - 20.0, FIELD_W, FIELD_H + _safe_top + 40.0), Color(0.0, 0.004, 0.03, 0.66 * env))   # the sky dims
	# a shaft of light from the top of the sky falls on her, in her colour
	var foot: float = float(e.pos.y) + 190.0
	draw_polygon(PackedVector2Array([Vector2(FIELD_W * 0.5 - 46.0, -_safe_top - 20.0), Vector2(FIELD_W * 0.5 + 46.0, -_safe_top - 20.0), Vector2(FIELD_W * 0.5 + 210.0, foot), Vector2(FIELD_W * 0.5 - 210.0, foot)]),
		PackedColorArray([Color(col, 0.24 * env), Color(col, 0.24 * env), Color(col, 0.0), Color(col, 0.0)]))
	# the bugs that scattered, flying off to the sides
	for g in _boss_ghosts:
		var gt: float = time_alive - float(g.t0)
		if gt < 0.0 or gt > 0.7:
			continue
		var gp: Vector2 = Vector2(g.pos) + Vector2(g.vel) * gt
		var ga: float = 1.0 - gt / 0.7
		var gsz: float = float(StageData.ENEMIES[g.type].size) * 1.35
		if EnemyRig.is_machine(String(g.type)):
			EnemyRig.draw_machine(self, String(g.type), gp, gsz, time_alive, float(g.ph), Vector2(g.vel).angle() - PI * 0.5, ga, 1.0, -1.0, 0.0, 0.0, 0.14, Vector2(g.vel).angle())
		elif EnemyRig.PARTS.has(String(g.type)):
			EnemyRig.draw_bug(self, String(g.type), gp, gsz, time_alive, float(g.ph), Vector2(g.vel).angle() - PI * 0.5, 0.6, 1.0, ga, 0.14, Vector2(g.vel).angle())
	return false

# a band of warning stripes on the HUD layer: `slide` -1..1 = where it is on its way across (0 = in place)
func _boss_stripe(y: float, h: float, col: Color, a: float, slide: float, dir: float) -> void:
	if a <= 0.01:
		return
	var x0: float = slide * FIELD_W
	_hc.draw_rect(Rect2(x0, y, FIELD_W, h), Color(0.02, 0.02, 0.05, 0.82 * a))
	var step := 30.0
	var off: float = fposmod(time_alive * 110.0 * dir, step)
	var x: float = x0 - step * 2.0 + off
	while x < x0 + FIELD_W:
		var l: float = maxf(x, x0)
		var r: float = minf(x + 13.0, x0 + FIELD_W - h * 0.7)
		if r > l:
			_hc.draw_colored_polygon(PackedVector2Array([Vector2(l + h * 0.7, y + 2.0), Vector2(r + h * 0.7, y + 2.0), Vector2(r, y + h - 2.0), Vector2(l, y + h - 2.0)]), Color(col, 0.9 * a))
		x += step
	_hc.draw_line(Vector2(x0, y), Vector2(x0 + FIELD_W, y), Color(col, a), 1.0)
	_hc.draw_line(Vector2(x0, y + h), Vector2(x0 + FIELD_W, y + h), Color(col, a), 1.0)

func _boss_name(e: Dictionary) -> String:
	var bname: String = String(StageData.ENEMIES[e.type].get("name", String(e.type).replace("_", " "))).to_upper()
	if e.get("mini", false) and e.type != "wrecker" and e.type != "smelter" and e.type != "refractor" and e.type != "tempest" and e.type != "overseer" and e.type != "thornwing":
		bname = "YOUNG " + bname
	return bname

# on the HUD layer (called with the boss bar): the stripes and her name as she enters, the one stripe
# of a mini-boss, the white flash as she bursts
func _boss_scene_hud(e: Dictionary) -> void:
	var col := _boss_col(String(e.type))
	if e.has("boom"):
		var fa: float = 1.0 - (float(e.dying) - float(e.boom)) / 0.5
		if fa > 0.0:
			_hc.draw_rect(Rect2(0.0, -_safe_top - 20.0, FIELD_W, FIELD_H + _safe_top + 40.0), Color(1, 1, 1, 0.9 * fa * fa))
		return
	if e.has("intro") and float(e.t) < BOSS_INTRO_T and not _preview:
		# the little introduction: one stripe slides in, the name on it, and it is gone
		var ik: float = float(e.t) / BOSS_INTRO_T
		var ia: float = smoothstep(0.0, 0.12, ik) * (1.0 - smoothstep(0.8, 1.0, ik))
		var iy: float = HUD_H + 150.0
		_boss_stripe(iy, 30.0, col, ia, 1.0 - smoothstep(0.0, 0.2, ik), 1.0)
		var nm := _boss_name(e)
		var nw: float = title_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 36.0
		_hc.draw_rect(Rect2(FIELD_W * 0.5 - nw * 0.5, iy + 1.0, nw, 28.0), Color(0.02, 0.02, 0.05, 0.95 * ia))
		_hc.draw_string(title_font, Vector2(0.0, iy + 21.0), nm, HORIZONTAL_ALIGNMENT_CENTER, FIELD_W, 16, Color(1, 1, 1, ia))
		return
	if not e.has("enter"):
		return
	var k: float = clampf(float(e.t) / BOSS_ENTER_T, 0.0, 1.0)
	var sa: float = 1.0 - smoothstep(0.86, 1.0, k)
	var slide: float = 1.0 - smoothstep(0.0, 0.16, k)
	_boss_stripe(HUD_H + 112.0, 22.0, col, sa, slide, 1.0)            # across the top, running right
	_boss_stripe(BASE_Y - 196.0, 22.0, col, sa, -slide, -1.0)        # across the bottom, running left
	# her name, once, large: it lands between two thin lines and is gone before control returns
	var na: float = smoothstep(0.26, 0.38, k) * (1.0 - smoothstep(0.82, 0.94, k))
	if na <= 0.01:
		return
	var nm2 := _boss_name(e)
	var fs := 42
	var w: float = title_font.get_string_size(nm2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if w > 430.0:
		fs = int(42.0 * 430.0 / w)
		w = title_font.get_string_size(nm2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var ny: float = FIELD_H * 0.56
	var land: float = smoothstep(0.26, 0.42, k)
	var band := Color(0.0, 0.0, 0.02, 0.0)
	var band_mid := Color(0.0, 0.0, 0.02, 0.72 * na)
	_hc.draw_polygon(PackedVector2Array([Vector2(0, ny - 62.0), Vector2(FIELD_W, ny - 62.0), Vector2(FIELD_W, ny - 20.0), Vector2(0, ny - 20.0)]), PackedColorArray([band, band, band_mid, band_mid]))
	_hc.draw_polygon(PackedVector2Array([Vector2(0, ny - 20.0), Vector2(FIELD_W, ny - 20.0), Vector2(FIELD_W, ny + 30.0), Vector2(0, ny + 30.0)]), PackedColorArray([band_mid, band_mid, band, band]))
	var sx: float = lerpf(1.35, 1.0, land)
	_hc.draw_set_transform(Vector2(FIELD_W * 0.5, ny), 0.0, Vector2(sx, 1.0))
	_hc.draw_string(title_font, Vector2(-w * 0.5 + 2.0, 2.0), nm2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col.darkened(0.6), 0.8 * na))
	_hc.draw_string(title_font, Vector2(-w * 0.5, 0.0), nm2, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, na))
	_hc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var lw: float = (w * 0.5 + 18.0) * land
	_hc.draw_line(Vector2(FIELD_W * 0.5 - lw, ny - 44.0), Vector2(FIELD_W * 0.5 + lw, ny - 44.0), Color(col, na), 1.5)
	_hc.draw_line(Vector2(FIELD_W * 0.5 - lw, ny + 14.0), Vector2(FIELD_W * 0.5 + lw, ny + 14.0), Color(col, na), 1.5)

# THE DEFEAT of a planet boss. Her last health goes: a beat of slow motion, a chain of bursts runs
# across her body for BOSS_DIE_T seconds, then she bursts in a white flash; every small bug left
# dies with her, and a rain of coins and gems flies to the hero. Then the stage ends as it always did.
# true = this function has dealt with her this frame (she stays on the field while it plays).
const BOSS_DIE_T := 1.3
const BOSS_DIE_LOOT := 1.9      # seconds after the burst for the rain to fly in
var _boss_falling := false   # a planet boss is going down (her last health gone, the burst, the rain) with no other boss left: nothing hurts him or the base, no card pick opens (2026-12-03)

func _boss_defeat_step(e: Dictionary, delta: float, live: Array) -> bool:
	if not e.has("dying"):
		if float(e.hp) > 0.0 or not _boss_planet(e) or not e.get("arrived", false):
			return false
		e["dying"] = 0.0
		e["burst_t"] = 0.0
		_boss_falling = true
		for o in enemies:   # (a Boss Rush pair: while the other one fights on, the fight goes on as usual)
			if _is_boss(o) and int(o.id) != int(e.id) and float(o.hp) > 0.0:
				_boss_falling = false
		e.erase("lock")
		e.laying = 0.0
		enemy_bullets.clear()
		_thorn_walls.clear()
		_spots.clear()
		hitstop = 0.4   # the beat
		shake = maxf(shake, 0.7)
		_buzz(160)
		Sfx.play("boss_kill", 0.7)
		_flush_dmg(int(e.id))
		live.append(e)
		return true
	e.dying = float(e.dying) + delta
	if not e.has("boom"):
		e.pos += Vector2(rng.randf_range(-1.6, 1.6), 14.0 * delta)   # she shudders and sinks
		shake = maxf(shake, 0.4)
		e.burst_t = float(e.burst_t) - delta
		if float(e.burst_t) <= 0.0:   # the chain of bursts across her body, quickening
			e.burst_t = lerpf(0.2, 0.07, clampf(float(e.dying) / BOSS_DIE_T, 0.0, 1.0))
			var bp: Vector2 = e.pos + Vector2(rng.randf_range(-1.0, 1.0) * float(e.r) * 1.1, rng.randf_range(-1.0, 1.0) * float(e.r) * 0.8)
			var bc: Color = [Color(1.0, 0.8, 0.4), Color(1.0, 0.55, 0.3), Color(1, 1, 1), _boss_col(String(e.type))][rng.randi() % 4]
			_burst(bp, rng.randf_range(12.0, 22.0), bc, 8)
			_fx_add(["nova", "impact", "prism_burst", "pop"][rng.randi() % 4], bp, rng.randf_range(46.0, 80.0), 0.35, rng.randf() * TAU, 1.8, bc)
			Sfx.play("kill", rng.randf_range(0.7, 1.2))
			_buzz(20)
		if float(e.dying) < BOSS_DIE_T:
			live.append(e)
			return true
		# the burst
		e["boom"] = float(e.dying)
		var def: Dictionary = StageData.ENEMIES[e.type]
		for o in enemies:   # every small bug left dies with her
			if not _is_boss(o) and o.type != "crate" and float(o.hp) > 0.0:
				o.hp = 0.0
				o["boom_kill"] = true   # (it leaves no drip, wreck or spores behind: _kill)
		wave_queue.clear()
		_runner_due.clear()
		_lanes.clear()
		_strikes.clear()
		enemy_bullets.clear()
		_thorn_walls.clear()
		_spots.clear()
		_kill(e)   # her worth, her shards, her gems and coins, her parts
		_spawn_shards(e, def)   # twice the pieces of an ordinary kill
		_boss_pieces(e, def)
		# (Luna s job 6: with her blast frames they play in place of the five novas, her shock picture in place of
		# the three wide rings, her debris on every fifth thrown piece; the same random numbers are drawn either way)
		for i in 5:
			var nv: Vector2 = e.pos + Vector2(rng.randf_range(-40, 40), rng.randf_range(-30, 30))
			var nr := rng.randf() * TAU
			if _blast_tex.is_empty():
				_fx_add("nova", nv, 120.0 + 60.0 * i, 0.55 + 0.08 * i, nr, 2.6, Color(1, 1, 1) if i % 2 == 0 else _boss_col(String(e.type)))
		if not _blast_tex.is_empty():
			_boss_fx.append({"kind": "blast", "pos": Vector2(e.pos), "life": BOSS_BLAST_T, "max": BOSS_BLAST_T})
		for i in 3:
			var ring := {"pos": Vector2(e.pos), "life": 0.5 + 0.2 * i, "max": 0.5 + 0.2 * i, "r": 180.0 + 120.0 * i, "col": Color(1.0, 0.9, 0.7)}
			if _shock_tex != null:
				ring["kind"] = "shock"
				_boss_fx.append(ring)
			else:
				rings.append(ring)
		var s0 := sparks.size()
		_burst(e.pos, float(e.r) * 1.6, Color(1.0, 0.85, 0.5), 40)
		if not _debris_tex.is_empty():
			for si in range(s0, sparks.size()):
				if (si - s0) % 5 == 0:
					sparks[si]["deb"] = (si - s0) / 5
		# the rain: more coins and gems than an ordinary boss kill throws, thrown high and wide
		for i in 16:
			gems.append({"pos": e.pos + Vector2(rng.randf_range(-60, 60), rng.randf_range(-40, 40)), "tier": 0, "coin": true, "life": 16.0,
				"value": (20.0 + 3.0 * stage) / 16.0, "vel": Vector2(rng.randf_range(-230, 230), rng.randf_range(-300, -60))})
		for i in (0 if _rc_on else 8):   # (the boss s XP gems: none in an Expedition)
			gems.append({"pos": e.pos + Vector2(rng.randf_range(-60, 60), rng.randf_range(-40, 40)), "tier": 1 + i % 3, "life": 16.0,
				"vel": Vector2(rng.randf_range(-200, 200), rng.randf_range(-280, -60))})
		hitstop = 0.3
		shake = 1.0
		_buzz(260)
		live.append(e)
		return true
	_boss_bar_in = maxf(_boss_bar_in - delta * 3.0, 0.0)
	var since: float = float(e.dying) - float(e.boom)
	if since > 0.6:
		_vacuum_t = maxf(_vacuum_t, 0.3)   # the rain flies to him
	if since < BOSS_DIE_LOOT and not (since > 1.0 and gems.is_empty()):
		live.append(e)
	else:
		_boss_falling = false   # she is gone: the fight (an Expedition's next wave) is as usual again
	return true   # (not kept once the rain is in: the wave is over and the stage ends as it does today)

# her own big pieces thrown out with the chunks: wings, claws, arms (the artist's pictures, as they are)
func _boss_pieces(e: Dictionary, def: Dictionary) -> void:
	var list: Array = []
	var sc: float = float(def.size) * 1.35 * 0.9 / 220.0
	match String(e.type):
		"hive_mother":
			sc = float(def.size) * 1.35 * 0.9 / 300.0
			for n in ["hive_wing", "hive_wing", "hive_claw_l", "hive_claw_r", "hive_sacs_empty"]:
				list.append(EnemyRig._t(n))
			var body: Texture2D = EnemyRig._t("hive_body")
			for gy in 2:
				for gx in 2:
					var at := AtlasTexture.new()
					at.atlas = body
					at.region = Rect2(body.get_width() * gx * 0.5, body.get_height() * gy * 0.5, body.get_width() * 0.5, body.get_height() * 0.5)
					list.append(at)
		"thornwing":   # its wings and claws fly off (EnemyRig picks them: Luna's, or the stand-in's before them; her six chunks come from _spawn_shards)
			sc = EnemyRig.thornwing_piece_scale(float(def.size) * 1.35)
			list = EnemyRig.thornwing_pieces()
		"queen":
			list = [EnemyRig._m("queen_arm_l"), EnemyRig._m("queen_arm_r")]
		"caldera":
			list = [EnemyRig._m("caldera_arm_l"), EnemyRig._m("caldera_arm_r")]
		"monolith":
			list = [EnemyRig._m("monolith_arm_l"), EnemyRig._m("monolith_arm_r")]
		"stormheart":
			list = [EnemyRig._m("stormheart_arm_l"), EnemyRig._m("stormheart_arm_r")]
		"prime":   # the Sentinel's two shield arms fly off (Luna's arm pictures; the rig itself draws her whole picture)
			list = [EnemyRig._m("prime_arm_l"), EnemyRig._m("prime_arm_r")]
		"tempest":   # its six plates fly apart
			sc = float(def.size) * 1.35 * 0.68 / 220.0
			for i in 6:
				list.append(EnemyRig._m("tempest_plate"))
		"refractor":
			if EnemyRig._mhas("refractor_plate"):   # its six plates fly apart
				sc = float(def.size) * 1.35 * 0.68 / 220.0
				for i in 6:
					list.append(EnemyRig._m("refractor_plate"))
	for i in list.size():
		var tex: Texture2D = list[i]
		var dir := Vector2.from_angle(TAU * i / float(list.size()) + rng.randf_range(-0.3, 0.3))
		_shards.append({"at": tex, "sz": tex.get_size() * sc, "pos": e.pos + dir * float(e.r) * 0.5, "vel": dir * rng.randf_range(160.0, 300.0) + Vector2(0, -90.0),
			"rot": rng.randf_range(-0.5, 0.5), "spin": rng.randf_range(-5.0, 5.0), "life": SHARD_LIFE * 1.5})

# THE MILESTONE: the first time each planet boss stage (10, 20 ... 60) is cleared in Standard, a boss
# trophy on top of everything else, once. Save "boss_trophies" = the stages already paid.
var _boss_trophy := {}          # what this win paid (the end screen's gold line)

static func boss_trophy_reward(stage_n: int) -> Dictionary:
	# + RECRUIT BEACONS (HERO-PROGRESSION-PLAN.md section 8, Beacons.campaign_first): a planet an open-10's worth, a mini-boss 2,
	# stage 60 a Legendary-tagged beacon too. A mini-boss stage pays only its beacons.
	var out := Beacons.campaign_first(stage_n)
	if StageData.boss_kind(stage_n) != "boss":
		return out
	if stage_n >= 60:
		out.merge({"crystals": 100, "coins": 6000, "core": 2, "lens": 1})   # a Legendary chest's worth (Store.KEY_CHESTS "l": its best roll and a lens)
	elif stage_n >= 40:
		out.merge({"crystals": 60, "key_e": 1})
	else:
		out.merge({"crystals": 40, "key_e": 1})
	return out

# pays it into `d` (Progress.grant) and notes the stage; {} when it is not a boss stage or was paid before
static func boss_trophy_take(d: Dictionary, stage_n: int) -> Dictionary:
	var rw := boss_trophy_reward(stage_n)
	if rw.is_empty():
		return {}
	var got = d.get("boss_trophies", [])
	if typeof(got) != TYPE_ARRAY:
		got = []
	for g in got:
		if int(g) == stage_n:
			return {}
	got.append(stage_n)
	d["boss_trophies"] = got
	Progress.grant(d, rw)
	if stage_n == Beacons.GUARANTEE_STAGE:   # the planet's open-10 completes an Uncommon hero you lack (Beacons, plan section 7)
		Beacons.mark_guarantee(d)
	return rw

# the end screen's line: the words in gold, then what it paid as icons
func _boss_trophy_row() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var l := UIKit.label("BOSS\nTROPHY", 14, UIKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_font_override("font", title_font)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	for k in _boss_trophy:
		var tex: Texture2D
		if k == "crystals":
			tex = UIKit.ic("ic_crystal", "ui_crystal")
		elif k == "coins":
			tex = UIKit.ic("ic_coin")
		elif Parts.ORDER.has(k):
			tex = Parts.icon(k)
		else:
			tex = Materials.icon(String(k))
		row.add_child(_loot_tile(tex, "+%s" % UIKit.num(int(_boss_trophy[k])), UIKit.GOLD, "Crystals" if k == "crystals" else ("Coins" if k == "coins" else (String(Parts.KINDS[k].name) if Parts.ORDER.has(k) else Materials.name_of(String(k))))))
	return row

# capture hooks: the boss of this stage, now (CAP_CALL="_dbg_boss_now"); her last health gone ("_dbg_boss_die")
func _dbg_boss_now() -> void:
	wave_index = waves.size() - 1
	wave_queue.clear()
	_spawn(StageData.boss_id(stage, StageData.boss_kind(stage) == "mini"))

func _dbg_boss_die() -> void:
	for e in enemies:
		if _is_boss(e):
			e.erase("enter")
			e.arrived = true
			e.hp = 0.0

# TOUGHER BUGS (Rudy, dev271 playtest: "you shoot them a few times and your weapons drill right
# through", "I can get shot multiple times and my health just goes down a little"). Three dials, all
# gentle on the first stages and full from stage 6: bug health, what a hit does to the hero (his
# health grows with his level, a bug's hit did not: it now grows a little every stage), and what a
# bug does to the base.
const TOUGH_HP := 1.15         # to stage 20, easing to TOUGH_LATE by stage 30 (1.3 everywhere lost every stage-30 and stage-45 test: the base fell by wave 4)
const TOUGH_LATE := 1.05
const HIT_HERO := 1.6
static var HIT_HERO_STAGE := 0.01   # (SIM_HIT_HERO_STAGE) was 0.03 (x4.19 at stage 60, against "more enemies, not harder hits"); now x1.54 (difficulty pass 2, REVIEW-difficulty-2.md)
const HIT_BASE := 1.15
const HIT_BASE_STAGE := 0.0
static var TOUGH_ON := true   # the sim can switch it off to compare
static var FIRE_CARRY := true   # FIRE PACE (2026-12-03): the time past a shot is carried; false = the old frame-bound pace (balance_sim SIM_FIRE_CARRY=0 compares)

func _ease_in() -> float:
	return clampf((stage - 1) / 5.0, 0.0, 1.0)

func _tough() -> float:
	return lerpf(1.0, lerpf(TOUGH_HP, TOUGH_LATE, clampf((stage - 20) / 10.0, 0.0, 1.0)), _ease_in()) if TOUGH_ON else 1.0

func _enemy_hit() -> float:
	return (lerpf(1.0, HIT_HERO, _ease_in()) * (1.0 + HIT_HERO_STAGE * maxi(stage - 6, 0)) if TOUGH_ON else 1.0) * (Runs.hit_ease(_run) if run_mode else 1.0)   # (an Expedition: the families with faster shots are eased, Runs.FAMILY_HIT)

func _base_hit() -> float:
	return lerpf(1.0, lerpf(HIT_BASE, 1.0, clampf((stage - 20) / 10.0, 0.0, 1.0)), _ease_in()) if TOUGH_ON else 1.0   # back to 1 by stage 30: the base is already the tight spot there

func _dbg_leave() -> void:   # captures: the pause menu with the "leave the stage?" card over it
	_toggle_pause()
	_confirm_leave()

# ---------------------------------------------------------------- SPECIALTY WEAPONS (2026-11-16)
# The unique weapon of a hero in the extra slot (Arsenal.SPECIALS), earned with all four of his
# weapons at mastery step 3. It fires BY ITSELF every few seconds beside the weapon in hand.
# Six of them: Snow Globe (frost), Dragon Breath (ember), Tesla Coil (sparks), Orbital Strike
# (rook), Rift (hollow), Glaive (nyx). Stand-in looks on the light layer until Luna paints them.
# Damage is in the units of a weapon row (x damage_mult x the element), sized to about a seventh
# on top of the weapon in hand.
var _sp_id := ""            # the hero whose Specialty is live ("" = not earned)
var _sp_t := 5.0            # seconds to the next one
var _sp_objs: Array = []    # what is in the air / on the field: {kind, pos, t, ...}
var _sp_said := false

const SP_PICS := ["globe", "globe_burst", "coil", "mark", "beam", "beam_hit", "rift", "glaive",
	"moon", "mine", "mine_pull", "icewall", "tentacle", "foxfire", "flare"]   # the second six (tools/cut_luna67.gd)

# one of Luna s Specialty pictures on the light layer, centred, turned; false when it is not painted
func _sp_pic(name: String, pos: Vector2, size: float, rot: float = 0.0, alpha: float = 1.0) -> bool:
	if not _fx_tex.has("spec_" + name):
		return false
	_fx.draw_set_transform(pos, rot, Vector2.ONE)
	_fx.draw_texture_rect(_fx_tex["spec_" + name], Rect2(Vector2(-size, -size) * 0.5, Vector2(size, size)), false, Color(1, 1, 1, alpha))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	return true

# the Tesla Coil is a solid object, so it is drawn with the bugs, not on the light layer
func _draw_special_solid() -> void:
	for o in _sp_objs:
		if String(o.kind).begins_with("hk_"):   # the second six: the moon, the mine, the ice wall, the tentacle
			_hk_sp_solid(o)
			continue
		if String(o.kind) != "coil" or not _fx_tex.has("spec_coil"):
			continue
		var k: float = clampf(1.0 - float(o.t) / float(o.dur), 0.0, 1.0)
		var s: float = 88.0 * (0.5 + 0.5 * clampf(k * 14.0, 0.0, 1.0)) * (1.0 + 0.25 * maxf(0.0, 1.0 - k * 10.0))   # lands with a little bounce
		Backdrop.dot(self, Vector2(o.pos) + Vector2(0, 5), s * 0.36, Color(0, 0, 0, 0.18))
		draw_texture_rect(_fx_tex["spec_coil"], Rect2(Vector2(o.pos) - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1.6, 1.5, 1.4, clampf(float(o.t) * 4.0, 0.0, 1.0)))   # lifted: her rust is dark against the night sky

func _special_setup(sv: Dictionary, hero: String) -> void:
	_sp_id = hero if Arsenal.SPECIALS.has(hero) and (_chip_special or bool(sv.get("special_test", false))) else ""   # it fires only when its gold chip sits in the weapon in hand (Chips)
	_sp_t = 5.0
	_sp_objs.clear()
	_sp_said = false
	for sn in SP_PICS:   # Luna s pictures (fx/special), loaded now and never in the middle of a draw
		var spath := "res://fx/special/spec_%s.png" % sn
		if _sp_id != "" and not _fx_tex.has("spec_" + sn) and ResourceLoader.exists(spath):
			_fx_tex["spec_" + sn] = load(spath)

func _sp_hit(e: Dictionary, units: float) -> void:
	if not _can_hurt(e):
		return
	var d: float = _through_shield(e, units * damage_mult * _elem_mult)
	stat_pilot_dmg += minf(d, maxf(float(e.hp), 0.0))
	stat_special_dmg += minf(d, maxf(float(e.hp), 0.0))
	_count_dmg("hero", d, e)
	_show_dmg(e, d, false, _elem_mult)
	e.hp -= d
	e.hit_t = HIT_FLINCH_T

# the bug with the most company: where an area weapon does the most
func _sp_crowd() -> Dictionary:
	var best := {}
	var best_n := -1
	for e in enemies:
		if not _can_hurt(e) or float(e.pos.y) < 50.0:
			continue
		var n := 0
		for o in enemies:
			if Vector2(o.pos).distance_to(e.pos) < 100.0:
				n += 1
		if n > best_n:
			best_n = n
			best = e
	return best

func _update_special(delta: float) -> void:
	if _sp_id == "":
		return
	var keep: Array = []
	var born: Array = []
	for o in _sp_objs:
		o.t = float(o.t) - delta
		if String(o.kind).begins_with("hk_"):   # the second six
			_hk_sp_update(o, delta, born)
		match String(o.kind):
			"globe":   # in the air; lands, freezes
				if float(o.t) <= 0.0:
					for e in enemies:
						if Vector2(e.pos).distance_to(o.to) < 95.0 + float(e.r) * 0.5:
							_sp_hit(e, 3.5)
							if _is_boss(e):
								e.slow_t = 2.0
								e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
							else:
								e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 1.6)
					_ice_patches.append({"pos": Vector2(o.to), "r": 95.0, "t": 2.5, "max": 2.5, "burn": false})
					if _fx_tex.has("spec_globe_burst"):
						_fx_add("spec_globe_burst", o.to, 150.0, 0.5, rng.randf() * TAU, 1.5, Color.WHITE)
					else:
						var bp := _shot_fx("burst")
						_fx_add(bp if bp != "" else "nova", o.to, 150.0 if bp != "" else 70.0, 0.45, rng.randf() * TAU, 1.7, Color.WHITE)
					_shot_bits(o.to, 8, 220.0)
					Sfx.play("boom", 1.15)
					shake = maxf(shake, 0.25)
			"breath":   # a cone of fire in front of him while it lasts
				o.tick = float(o.tick) - delta
				if float(o.tick) <= 0.0:
					o.tick = 0.15
					var from := _muzzle_world()
					for e in enemies:
						var to_e: Vector2 = Vector2(e.pos) - from
						if to_e.length() < 300.0 + float(e.r) and absf(Vector2(o.dir).angle_to(to_e)) < 0.55:
							_sp_hit(e, 1.1)
							if e.type != "spore":
								_ignite(e, 2.0, (0.004 if _is_boss(e) else 0.025) * float(e.hp_max))
			"coil":   # sits where he dropped it and zaps the nearest bug
				o.tick = float(o.tick) - delta
				if float(o.tick) <= 0.0:
					o.tick = 0.45
					var near := {}
					for e in enemies:
						if _can_hurt(e) and Vector2(e.pos).distance_to(o.pos) < 165.0 and (near.is_empty() or Vector2(e.pos).distance_to(o.pos) < Vector2(near.pos).distance_to(o.pos)):
							near = e
					if not near.is_empty():
						_sp_hit(near, 1.05)
						zaps.append({"a": Vector2(o.pos), "b": Vector2(near.pos), "life": 0.2, "seed": rng.randf() * 100.0})
						Sfx.play("hit_soft", 1.4)
			"orbital":   # a mark that follows its bug, then the beam
				for e in enemies:
					if int(e.id) == int(o.id):
						o.pos = Vector2(e.pos)
				if float(o.t) <= 0.0:
					for e in enemies:
						if Vector2(e.pos).distance_to(o.pos) < 58.0 + float(e.r) * 0.5:
							_sp_hit(e, 14.0 if int(e.id) == int(o.id) else 5.5)
					born.append({"kind": "beam", "pos": Vector2(o.pos), "t": 0.4, "dur": 0.4})
					if _fx_tex.has("spec_beam_hit"):
						_fx_add("spec_beam_hit", o.pos, 130.0, 0.45, rng.randf() * TAU, 1.5, Color.WHITE)
					Sfx.play("shot_heavy", 1.3)
					shake = maxf(shake, 0.3)
			"rift":   # drags bugs in; swallows the weak
				o.tick = float(o.tick) - delta
				var bite: bool = float(o.tick) <= 0.0
				if bite:
					o.tick = 0.3
				for e in enemies:
					var d: float = Vector2(e.pos).distance_to(o.pos)
					if _is_boss(e) or not _can_hurt(e) or d > 135.0:
						continue
					e.pos = Vector2(e.pos) + (Vector2(o.pos) - Vector2(e.pos)).limit_length(70.0 * delta)
					if bite and d < 60.0:
						if float(e.hp) < 0.25 * float(e.hp_max) and d < 48.0:
							_sp_hit(e, 99.0)   # swallowed
							_fx_add("impact", e.pos, 30.0, 0.3, rng.randf() * TAU, 0.4, Color(0.8, 0.5, 1.0))
						else:
							_sp_hit(e, 0.8)
			"glaive":   # out and back along one line, cutting each bug once each way
				var k: float = clampf(1.0 - float(o.t) / float(o.dur), 0.0, 1.0)
				var leg := 0 if k < 0.5 else 1
				o.pos = (Vector2(o.from) if leg == 0 else _muzzle_world()) + Vector2(o.dir) * 330.0 * sin(PI * k)
				for e in enemies:
					var key := "%d_%d" % [int(e.id), leg]
					if not o.hits.has(key) and Vector2(e.pos).distance_to(o.pos) < 44.0 + float(e.r) * 0.5:   # as wide as the blade is drawn
						o.hits[key] = true
						_sp_hit(e, 6.0)
						_fx_add("impact", e.pos, 24.0, 0.2, rng.randf() * TAU, 1.6, Color(1.0, 0.5, 0.5))
		if float(o.t) > 0.0:
			keep.append(o)
	keep.append_array(born)
	_sp_objs = keep
	if picking:
		return
	_sp_t -= delta
	if _sp_t > 0.0:
		return
	var crowd := _sp_crowd()
	if crowd.is_empty():
		_sp_t = 0.5   # nothing to fire at yet
		return
	_sp_t = float(Arsenal.SPECIALS[_sp_id].cd)
	var from0 := _muzzle_world()
	if not _sp_said:
		_sp_said = true
		pass   # (a shout text stood here: trimmed, Rudy 2026-11-18: less clutter)
	if _hk != "":   # the second six
		_hk_sp_fire(crowd, from0)
	match _sp_id:
		"frost":
			_sp_objs.append({"kind": "globe", "pos": from0, "from": from0, "to": Vector2(crowd.pos), "t": 0.5, "dur": 0.5})
			Sfx.play("shot_ball", 0.8)
		"ember":
			_sp_objs.append({"kind": "breath", "pos": from0, "dir": (Vector2(crowd.pos) - from0).normalized(), "t": 1.3, "dur": 1.3, "tick": 0.0})
			Sfx.play("stream", 0.7, 6.0)
		"sparks":
			var coil_at: Vector2 = Vector2(soldier_pos) + Vector2(0, -30)
			var coil_crowd: Dictionary = _sp_crowd()   # tossed under the thickest group, so its 165 px reach has bugs in it (it used to land beside him, often out of reach)
			if not coil_crowd.is_empty():
				coil_at = Vector2(coil_crowd.pos) + Vector2(0, 80)
				coil_at.y = minf(coil_at.y, soldier_pos.y - 30.0)
			_sp_objs.append({"kind": "coil", "pos": coil_at, "t": 6.0, "dur": 6.0, "tick": 0.2})
			Sfx.play("shot_charge", 1.2)
		"rook":
			var tough: Dictionary = crowd
			for e in enemies:
				if _can_hurt(e) and float(e.hp) > float(tough.hp):
					tough = e
			_sp_objs.append({"kind": "orbital", "pos": Vector2(tough.pos), "id": int(tough.id), "t": 0.9, "dur": 0.9})
			Sfx.play("shot_charge", 0.8)
		"hollow":
			_sp_objs.append({"kind": "rift", "pos": Vector2(crowd.pos), "t": 3.0, "dur": 3.0, "tick": 0.2})
			Sfx.play("shot_heavy", 0.7)
		"nyx":
			_sp_objs.append({"kind": "glaive", "pos": from0, "from": from0, "dir": (Vector2(crowd.pos) - from0).normalized(), "t": 1.1, "dur": 1.1, "hits": {}})
			Sfx.play("shot_ball", 1.3)
	_kick(1.2)

func _draw_special() -> void:
	if _sp_objs.is_empty():
		return
	var cols: Array = Shots.colours(_shot_key)
	var core: Color = cols[0]
	var glow: Color = cols[1]
	for o in _sp_objs:
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var k: float = clampf(1.0 - float(o.t) / maxf(float(o.get("dur", 1.0)), 0.01), 0.0, 1.0)
		if String(o.kind).begins_with("hk_"):   # the second six
			_hk_sp_draw(o, k, core, glow)
			continue
		match String(o.kind):
			"globe":
				var p: Vector2 = Vector2(o.from).lerp(o.to, k) + Vector2(0, -60.0 * sin(PI * k))
				if not _sp_pic("globe", p, 56.0 + 18.0 * sin(PI * k), time_alive * 3.0):   # Luna s globe, a little bigger at the top of its arc
					_fx.draw_circle(p, 13.0, Color(glow, 0.3))
					_fx.draw_arc(p, 9.0, 0.0, TAU, 20, core, 2.0, true)
					_fx.draw_circle(p, 4.0, Color(core, 0.9))
				_fx.draw_arc(o.to, 95.0, 0.0, TAU, 40, Color(glow, 0.35), 1.5, true)
			"breath":
				var from := _muzzle_world()
				var dir: Vector2 = o.dir
				var a := clampf(k * 6.0, 0.0, 1.0) * clampf(float(o.t) * 5.0, 0.0, 1.0)
				var se := Shots.tex(_shot_key, "stream_end")
				if se != null:
					var ex := dir * 330.0
					var ey := dir.orthogonal() * 170.0 * (0.92 + 0.08 * sin(time_alive * 30.0))
					var o0 := from - dir * 24.0
					var c0 := Color(1, 1, 1, a)
					_fx.draw_polygon(PackedVector2Array([o0 - ey, o0 + ex - ey, o0 + ex + ey, o0 + ey]), PackedColorArray([c0, c0, c0, c0]), PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), se)
				else:
					_fx.draw_colored_polygon(PackedVector2Array([from, from + dir.rotated(-0.55) * 200.0, from + dir * 215.0, from + dir.rotated(0.55) * 200.0]), Color(glow, 0.45 * a))
			"coil":
				var pulse := 0.6 + 0.4 * sin(time_alive * 12.0)
				# a coil that can be SEEN: a glowing ball on three stacked rings, its reach marked (was a 14 px dot)
				_fx.draw_circle(o.pos, 30.0, Color(glow, (0.08 if _fx_tex.has("spec_coil") else 0.22) * pulse))
				if _fx_tex.has("spec_coil"):   # Luna s coil is drawn solid (_draw_special_solid); here only the light of its ball
					_fx.draw_circle(o.pos, 9.0, Color(glow, 0.35 * pulse))
				else:
					for ri in 3:
						_fx.draw_arc(Vector2(o.pos) + Vector2(0, 10.0 + 9.0 * ri), 13.0 - 2.5 * ri, 0.0, TAU, 20, Color(glow.lerp(core, 0.3), 0.75), 2.0, true)
					_fx.draw_arc(o.pos, 14.0, 0.0, TAU, 20, Color(glow.lerp(core, 0.5), 0.95), 3.0, true)
					_fx.draw_circle(o.pos, 6.5, core)
				for zi in 3:   # little arcs crackling off the ball
					var za := time_alive * 9.0 + zi * 2.1
					_fx.draw_line(Vector2(o.pos) + Vector2.RIGHT.rotated(za) * 14.0, Vector2(o.pos) + Vector2.RIGHT.rotated(za + 0.5) * (24.0 + 6.0 * sin(time_alive * 31.0 + zi)), Color(core, 0.8), 1.5, true)
				_fx.draw_arc(o.pos, 165.0, 0.0, TAU, 48, Color(glow, 0.22), 1.2, true)
			"orbital":
				if not _sp_pic("mark", o.pos, 150.0 - 70.0 * k, time_alive * 1.5, 0.6 + 0.4 * k):   # Luna s reticle closes on the bug
					_fx.draw_arc(o.pos, 58.0 * (1.0 - k) + 14.0, 0.0, TAU, 32, Color(core, 0.5 + 0.5 * k), 2.0, true)
					_fx.draw_line(Vector2(o.pos) + Vector2(-9, 0), Vector2(o.pos) + Vector2(9, 0), Color(core, 0.9), 1.5)
					_fx.draw_line(Vector2(o.pos) + Vector2(0, -9), Vector2(o.pos) + Vector2(0, 9), Color(core, 0.9), 1.5)
			"beam":
				var fade := clampf(float(o.t) / 0.4, 0.0, 1.0)
				var px: float = float(o.pos.x)
				if _fx_tex.has("spec_beam"):   # Luna s strip repeated up to the top of the screen, sliding down
					var bw := 84.0 * (0.8 + 0.2 * fade)
					var bh := bw * 512.0 / 150.0
					var by: float = float(o.pos.y) - bh + fposmod(time_alive * 900.0, bh)
					while by > -bh - 20.0:
						_fx.draw_texture_rect(_fx_tex["spec_beam"], Rect2(px - bw * 0.5, by, bw, bh), false, Color(1, 1, 1, fade))
						by -= bh
				else:
					_fx.draw_rect(Rect2(px - 34.0, -20.0, 68.0, float(o.pos.y) + 20.0), Color(glow, 0.3 * fade))
					_fx.draw_rect(Rect2(px - 15.0, -20.0, 30.0, float(o.pos.y) + 20.0), Color(glow.lerp(core, 0.6), 0.7 * fade))
					_fx.draw_rect(Rect2(px - 6.0, -20.0, 12.0, float(o.pos.y) + 20.0), Color(1, 1, 1, fade))
					_fx.draw_circle(o.pos, 58.0 * (1.2 - 0.3 * fade), Color(glow, 0.35 * fade))
			"rift":
				var grow := clampf(k * 5.0, 0.0, 1.0) * clampf(float(o.t) * 3.0, 0.0, 1.0)
				_fx.draw_circle(o.pos, 135.0 * grow, Color(glow, 0.06))
				if not _sp_pic("rift", o.pos, 190.0 * grow, time_alive * 1.6, minf(grow * 1.3, 1.0)):   # Luna s spiral, turning slowly
					for i in 4:
						var a0 := time_alive * (3.0 + i) + i * 1.6
						_fx.draw_arc(o.pos, (52.0 - 11.0 * i) * grow, a0, a0 + PI * 1.3, 18, Color(glow.lerp(core, 0.15 * i), 0.85 - 0.12 * i), 2.6, true)
			"glaive":
				var sp := time_alive * 22.0
				# a glaive that can be SEEN: twice the size, two blades and a faint disc (was 17 px)
				_fx.draw_circle(o.pos, 34.0, Color(glow, 0.14))
				if _sp_pic("glaive", o.pos, 84.0, -sp * 0.8):   # Luna s three blades, spun fast (cutting edges leading)
					continue
				_fx.draw_arc(o.pos, 32.0, sp, sp + PI * 0.9, 20, Color(glow, 0.7), 9.0, true)
				_fx.draw_arc(o.pos, 32.0, sp + 0.12, sp + PI * 0.8, 20, core, 3.4, true)
				_fx.draw_arc(o.pos, 32.0, sp + PI, sp + PI * 1.9, 20, Color(glow, 0.7), 9.0, true)
				_fx.draw_arc(o.pos, 32.0, sp + PI + 0.12, sp + PI * 1.8, 20, core, 3.4, true)
				_fx.draw_circle(o.pos, 5.0, core)

# ------------------------------------------------------------------ WEAPON CHIPS (Chips, 2026-11-16)
# Up to three chips sit in the weapon in hand; each makes every Nth shot do something more.
# _chip_shot marks the shot as it leaves the barrel, _chip_hit does what only happens on a hit.
var _chips: Array = []          # [{id, every}]
var _chip_special := false      # the gold Specialty chip sits in this weapon

func _chip_shot(nb: Dictionary) -> void:
	if _chips.is_empty():
		return
	var n := int(nb.get("sn", 0))
	var ids: Array = []
	for c in _chips:
		if n % int(c.every) != 0:
			continue
		var id := String(c.id)
		if ids.has(id):
			continue   # each chip once a shot: his Lv.95 Veteran edge may be the same chip as one fitted (they never stack)
		ids.append(id)
		match id:
			"frag":
				nb.splash = maxf(float(nb.get("splash", 0.0)) * 1.25, 46.0)
			"drill":
				nb.pierce = true
			"sure":
				if not nb.lucky:
					nb.lucky = true
					nb.big = true
					nb.dmg = float(nb.dmg) * _crit_dmg
			"over":
				nb.dmg = float(nb.dmg) * 2.5
				nb.big = true
			"cryo":
				nb.frost = true
				nb.fslow = maxf(float(nb.get("fslow", 0.0)), 0.3)
			"fire":
				nb.burn = true
			"arc":
				nb.spark = maxi(int(nb.get("spark", 0)), 1)
	if ids.is_empty():
		return
	nb["chip"] = ids
	if ids.has("split"):   # two more beside it (a stream sends two loose pellets, so the ribbon stays one)
		for a in [-0.13, 0.13]:
			var tw: Dictionary = nb.duplicate(true)
			tw.vel = Vector2(tw.vel).rotated(a)
			tw.hits = []
			tw.chip = []
			tw.dmg = float(tw.dmg) * 0.6   # the two extra shots are smaller: about +13% damage in all
			if String(tw.get("shape", "")) == "stream":
				tw.shape = "pellet"
			bullets.append(tw)

func _chip_hit(b: Dictionary, e: Dictionary) -> void:
	var ids: Array = b.chip
	if ids.is_empty():
		return
	for id in ids:
		match String(id):
			"stun":
				if not _is_boss(e):
					e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 0.6)
			"mark":
				e.mark_t = maxf(float(e.get("mark_t", 0.0)), 1.5)
			"leech":
				pilot_hp = minf(pilot_hp + pilot_hp_max * 0.01, pilot_hp_max)
			"guard":
				shield = minf(shield + shield_max * 0.005, shield_max)
			"reaper":
				if not _is_boss(e) and _can_hurt(e) and float(e.hp) < float(e.hp_max) / 3.0:
					e.hp = minf(float(e.hp), 0.5)   # the shot that carries it finishes the bug
			"bounty":
				for i in 2:
					gems.append({"pos": Vector2(e.pos) + Vector2(rng.randf_range(-12, 12), rng.randf_range(-8, 8)), "tier": 0, "coin": true, "life": 16.0,
						"value": 2.0 + stage * 0.4, "vel": Vector2(rng.randf_range(-70, 70), rng.randf_range(-110, -40))})
	# a small flash in the chip s own colour, so a trigger can be seen
	_fx_add("impact", b.pos, 30.0, 0.26, rng.randf() * TAU, 1.9, Chips.color(String(ids[0])))
	b.chip = []   # once per shot, also when it flies on through

# ------------------------------------------------------------------ THE TRY WINDOW AS A FIRING RANGE (2026-11-16)
# Rudy: a short preview of how it shoots, not a whole fight. In the Try window (_preview) no wave
# ever arrives: five target bugs hold a formation, sway a little and come back a moment after
# they are shot down. The hero, his weapon, its chips and every hit are the real fight s own.
const RANGE_SLOTS := [Vector2(0.28, 0.36), Vector2(0.5, 0.3), Vector2(0.72, 0.36), Vector2(0.39, 0.45), Vector2(0.61, 0.45)]
var _range_t: Array = [0.2, 0.35, 0.5, 0.65, 0.8]

func _range_step(delta: float) -> void:
	var kept: Array = []
	var bounty := false
	for ch in _chips:
		bounty = bounty or String(ch.id) == "bounty"
	_streak = 0   # no streak shouts on the range
	for g in gems:   # nothing to pick up on the range, except the coins a Bounty chip knocks loose
		if bounty and g.get("coin", false):
			kept.append(g)
	gems = kept
	for i in RANGE_SLOTS.size():
		var here := false
		for e in enemies:
			if int(e.get("dummy", -1)) == i:
				here = true
				break
		if here:
			continue
		_range_t[i] = float(_range_t[i]) - delta
		if float(_range_t[i]) > 0.0:
			continue
		_range_t[i] = 1.1
		var home := Vector2(FIELD_W * RANGE_SLOTS[i].x, FIELD_H * RANGE_SLOTS[i].y)
		var e := _make_enemy("scout", home - Vector2(0, 70))
		for tries in 8:   # a plain target: no armoured or shielded variant
			if not e.has("variant"):
				break
			e = _make_enemy("scout", home - Vector2(0, 70))
		e["dummy"] = i
		e["home"] = home
		e.hp = float(e.hp) * 3.0   # tough enough that a chip s trick is seen landing
		e.hp_max = e.hp
		enemies.append(e)

# capture hook: Luna s effects pack 1 all on screen at once (tools/dev/capture.gd CAP_CALL)
func _dbg_fx1() -> void:
	var kinds := ["drifter", "scout", "spitter", "drifter", "scout", "spitter"]
	for i in 6:
		_spawn(kinds[i], Vector2(70.0 + 68.0 * i, 250.0 + 40.0 * (i % 2)))
		var e: Dictionary = enemies[enemies.size() - 1]
		e.hp = 99999.0
		e.hp_max = 99999.0
		e.freeze_t = 99.0 if i < 2 else 0.0
		if i == 2 or i == 3:
			e.slow_t = 99.0
			e.slow = 0.3
		if i >= 4:
			e.burn_t = 99.0
			e.burn_dps = 0.0
	_fire_patches.append({"pos": Vector2(120, 430), "life": 99.0, "max": 99.0, "r": 60.0, "ph": 1.0})
	_fire_patches.append({"pos": Vector2(215, 440), "life": 99.0, "max": 99.0, "r": 44.0, "ph": 2.2})
	_ice_patches.append({"pos": Vector2(360, 430), "r": 95.0, "t": 50.0, "max": 99.0, "burn": false})
	zaps.append({"a": Vector2(90, 520), "b": Vector2(240, 560), "life": 9.0, "seed": 3.0})
	zaps.append({"a": Vector2(240, 560), "b": Vector2(400, 520), "life": 9.0, "seed": 8.0, "col": Color(0.4, 1.0, 0.5)})
	_fx_add("nova", Vector2(240, 640), 150.0, 6.0, 0.0, 1.2, Color(0.31, 0.88, 1.0))

func _dbg_fx1b() -> void:
	_railstorm = true
	_beam_t = BEAM_T
	_beam_cd = 99.0
	_wall_t = WALL_T * 0.8
	_wall_at = soldier_pos + Vector2(0.0, -WALL_UP)
	for i in 14:
		_wake_pts.append({"pos": Vector2(60.0 + 26.0 * i, 610.0 + 14.0 * sin(i * 0.7)), "life": WAKE_T * (0.3 + 0.05 * i)})

# capture hooks: Luna s effects pack 2 (tools/dev/capture.gd CAP_CALL="_dbg_fx2" / "_dbg_fx2b")
# what sits ON the bugs and round the hero: plates, bubbles, marks, a rod, hunters, pods, the four enemy
# shots, the lane and a runner, the aura, the wingmen
func _dbg_fx2() -> void:
	wave_spawn_t = 999.0   # the stage s own bugs hold off
	var kinds := ["drifter", "scout", "drifter", "spitter", "scout", "spitter"]
	for i in 6:
		var e := _make_enemy(kinds[i], Vector2(60.0 + 62.0 * i, 190.0 + 46.0 * (i % 2)))
		e.erase("variant")
		e.erase("shield_hp")
		e.hp_max = 999999.0
		e.hp = 999999.0
		e["dummy"] = 90 + i
		e["home"] = Vector2(e.pos)
		if i < 2:
			e["variant"] = "armoured"
			e.hp = e.hp_max * (1.0 if i == 0 else 0.55)
			e["plates"] = 3 if i == 0 else 2
		elif i < 4:
			e["variant"] = "shielded"
			e["shield_max"] = 999999.0
			e["shield_hp"] = 999999.0 if i == 2 else 250000.0
		else:
			e["mark_t"] = 99.0
		if i == 5 or i == 1:
			e["rod_t"] = 99.0
			e["rod_k"] = 0.0
		enemies.append(e)
		if i == 4 or i == 0:
			_leeches.append({"eid": int(e.id), "life": 99.0, "k": 0.0, "ph": float(i)})
			_leeches.append({"eid": int(e.id), "life": 99.0, "k": 0.0, "ph": float(i) + 2.6})
	_thunder = true
	for i in 4:
		var sp := _make_enemy("spore", Vector2(70.0 + 44.0 * i, 330.0 + 14.0 * (i % 2)))
		sp.hp = 999999.0
		sp["dummy"] = 80 + i
		sp["home"] = Vector2(sp.pos)
		enemies.append(sp)
	var shots := ["bossgoo", "poison", "lava", "rivet"]
	for i in 4:
		enemy_bullets.append({"pos": Vector2(60.0 + 60.0 * i, 420.0), "vel": Vector2(0.0, 4.0), "kind": shots[i], "ph": float(i), "boss": true, "base": false})
		enemy_bullets.append({"pos": Vector2(90.0 + 60.0 * i, 480.0), "vel": Vector2(4.0, 3.0) if i % 2 == 0 else Vector2(-4.0, 3.0), "kind": shots[i], "ph": float(i) + 1.0, "boss": true, "base": false})
	_lanes.append({"x": 345.0, "t": 99.0})
	_lanes.append({"x": 430.0, "t": 4.7})
	_sig_aura = Heroes.element_of(_hero_id)
	_wingmen = true

# what lies on the GROUND and at the base: a lava pool, a slow field, the five planet dangers landing, the
# dome shell (always there), the Coolant Vent mist. `set_id` = whose colour the slow field wears
func _dbg_fx2b(set_id: String = "scavenger") -> void:
	wave_spawn_t = 999.0
	_bolt_set = set_id
	_shot_key = set_id
	_ice_patches.append({"pos": Vector2(110, 250), "r": 62.0, "t": 50.0, "max": 99.0, "burn": true})
	_ice_patches.append({"pos": Vector2(350, 250), "r": 62.0, "t": 50.0, "max": 99.0, "burn": false})
	for i in 2:
		var e := _make_enemy("scout", Vector2(110.0 + 240.0 * i, 240.0))
		e.erase("variant")
		e.hp_max = 999999.0
		e.hp = 999999.0
		e["dummy"] = 90 + i
		e["home"] = Vector2(e.pos)
		enemies.append(e)
	var names := ["strike_scrap", "strike_eruption", "strike_shards", "strike_lightning", "strike_laser"]
	for i in 5:
		if _fx_tex.has(names[i]):
			_fx_add(names[i], Vector2(80.0 + 160.0 * (i % 3), 420.0 + 130.0 * (i / 3)) + Vector2(80.0 if i >= 3 else 0.0, 0.0), STRIKE_R * 2.1, 40.0, 0.0, 1.35, Color.WHITE)
	if not _bcards.has("coolant_vent"):
		_bcards.append("coolant_vent")

# capture hook (CAP_CALL="_dbg_fx5"): a row of enemy deaths, each a little further along, so every pop frame
# shows in one picture (the old ring and dots while Luna's pop is not there), then again every 0.5 s
func _dbg_fx5() -> void:
	wave_spawn_t = 999.0
	for i in 5:
		_death_burst(Vector2(60.0 + 90.0 * i, 300.0), 22.0, Color(1.0, 0.8, 0.4), 7)
		var age := 0.4 * (float(i) + 0.5) / 5.0
		if not _pops.is_empty():
			_pops[-1].life = 0.4 - age
		else:
			rings[-1].life = 0.4 - age
	_death_burst(Vector2(240.0, 460.0), 60.0, Color(0.5, 1.0, 0.6), 12)
	get_tree().create_timer(0.5).timeout.connect(_dbg_fx5)

# capture hook (CAP_CALL="_dbg_fx6|abil", "_dbg_fx6|watch" or "_dbg_fx6|boss"): Luna's job 6 moments, with her
# pictures when cut, else today's stand-ins. abil = avalanche, ink, roar, junk storm, the phantoms and an Echo
# decoy all at once (again every 0.5 s); watch = Night Watch's ring; boss = this stage's boss, falling at once.
# (No damage: the effects are put straight on the list with zero damage.)
func _dbg_fx6(which: String = "abil") -> void:
	wave_spawn_t = 999.0
	if which == "boss":
		_dbg_boss_now()
		_dbg_boss_die()
		for e in enemies:
			if _is_boss(e):
				e.pos = Vector2(FIELD_W * 0.5, 300.0)   # on screen (she would still be flying in from the top)
		return
	if which == "watch":
		_ult_kind = "watch"
		_ult_live = 99.0
		return
	_ult_kind = "mirror"
	_ult_live = 99.0
	_phantoms = 3
	_echo_t = time_alive
	_echo_at = soldier_pos + Vector2(110.0, -120.0)
	_hk_ab = [{"kind": "wall", "t": 0.4, "dur": 0.7, "shove": 0.0, "dmg": 0.0, "slow": false, "hits": {}},
		{"kind": "ink", "t": 2.0, "dur": 4.0},
		{"kind": "roar", "t": 0.35, "dur": 0.6},
		{"kind": "junk", "t": 2.0, "dur": 4.0, "k": 0.0, "dmg": 0.0, "coins": false, "drops": []}]
	get_tree().create_timer(0.5).timeout.connect(_dbg_fx6.bind(which))

# capture hook (CAP_CALL="_dbg_fx7|<what>"): Luna's job 7 moments, again every 1.5 s. <what> = a theme (fortress,
# war_machine, lifeline, starfall, prospector: its Core Pulse power), "plain" (the plain Core Pulse) or "cast" (the
# hero's ability, flare and aura). Waves stop; six still bugs stand in the sky for the pulse and the missiles.
# "war_one": War Machine on ONE still bug (as on a lone boss: all twelve missiles on one spot); "war_moving": War
# Machine on six bugs that keep flying (the missiles follow them).
func _dbg_fx7(which: String = "plain") -> void:
	wave_spawn_t = 999.0
	var want: int = 1 if which == "war_one" else 6
	if enemies.size() < want:
		for i in want:
			var e := _make_enemy("scout", Vector2(70.0 + 68.0 * i, 260.0 + 70.0 * (i % 3)) if want > 1 else Vector2(240.0, 300.0))
			if which != "war_moving":
				e["freeze_t"] = 999.0
			e.hp_max = 1.0e9
			e.hp = 1.0e9
			enemies.append(e)
	if which.begins_with("war_"):   # war_one / war_moving: the War Machine pulse
		_pulse_theme = "war_machine"
		_dbg_pulse()
		get_tree().create_timer(1.5).timeout.connect(_dbg_fx7.bind(which))
		return
	if which == "cast":
		_ult_t = 0.0
		_ult_flash = 1.0
		_ability_effect(_hero_id, false)
		_aura7_start = time_alive
		_aura7_end = time_alive + maxf(1.0, _ult_live if _timed_move(_hero_id) else 0.0)
		if _rig_view:
			_rig_view.cast()
	else:
		_pulse_theme = "" if which == "plain" else which
		_dbg_pulse()
	get_tree().create_timer(1.5).timeout.connect(_dbg_fx7.bind(which))

# ==== HORDE AND BOSS RUSH GROW WITH YOU (LONGEVITY-MAP.md item 5; REVIEW-fz-modes.md) ====
# Both modes used to be built at the player's own best stage, so a better kit met tougher bugs and the climb stayed
# flat with the kit. Now each is built at ONE strength for everyone (Horde.SCALE_STAGE, BossRush.SCALE_STAGE).
# `stage` stays his (the planet, the pay, how hard a bug hits); only bug health is brought to the scale, here and
# exactly: the scale stage's health over his own, through every stage dial of _hp_mult (StageData.hp_mult, _tough,
# _no_turret_hp). A strong kit starts further up (Horde.start_wave, BossRush.start_round): the waves before it are
# put in the list unplayed, the true wave number is the score, the coins and drops count the waves fought (_fz_from).
var _fz_from := 0   # the wave / round this run started at (0 = the first; only Horde and Boss Rush move it)

func _fz_modes_start() -> void:   # (from _start_stage, every fight: the scales go back to 1 outside these modes)
	_fz_from = 0
	Horde.scale = 1.0
	BossRush.scale = 1.0
	if not (horde or boss_rush) or _preview:
		return
	var d := _read_save()
	if horde:
		Horde.scale = _fz_stage_hp(Horde.scale_stage(stage)) / maxf(_fz_stage_hp(stage), 0.001)   # (never above his own stage: Horde opens at 12)
		_fz_from = Horde.start_wave(d, stage)
		_horde_best = Horde.best(d)   # (the best on this scale: the end screen's NEW BEST)
		while waves.size() <= _fz_from:
			waves.append(Horde.wave(stage, waves.size()))
	else:
		BossRush.scale = _fz_stage_hp(mini(BossRush.SCALE_STAGE, stage)) / maxf(_fz_stage_hp(stage), 0.001)   # (never above his own stage either)
		_fz_from = BossRush.start_round(d, stage)
		while waves.size() <= _fz_from:
			waves.append(BossRush.wave(waves.size()))
	wave_index = _fz_from

# a bug's health on stage `s` from every stage dial _hp_mult reads (the stage is put back at once)
func _fz_stage_hp(s: int) -> float:
	var keep := stage
	stage = s
	var v := StageData.hp_mult(s, false) * _tough() * _no_turret_hp()
	stage = keep
	return v

# captures: jump a Boss Rush to round k (12+ = a pair)
func _dbg_rush(k) -> void:
	wave_index = int(k)
	while waves.size() <= wave_index:
		waves.append(BossRush.wave(waves.size()))
	enemies.clear()
	wave_queue.clear()
	_start_wave()

# ================================================================== THE SECOND SIX (2026-11-27)
# Orbit (ion, the sniper), Gizmo (scavenger, the collector), Tundra (frost, the tank), Inkwell (void, the
# controller), Mirage (nightmare, the trickster), Blaze (solar, the brawler). Rudy: "I don't want them to
# have the same firing style", so each has HIS version of the four weapon classes: HERO_WPN is laid over
# the class's WEAPONS row (in _weapon()), and the keys it adds are read here:
#   _hk_shot   what the weapon puts on a shot as it leaves the barrel (+ the passives, cards, abilities)
#   _hk_trick  the twin pistols' every-3rd trick, per hero        _hk_volley  what rides on a whole volley
#   _hk_move   shots that do not fly straight (the moon disc, weaving wisps, the small sun)
#   _hk_pre    what changes the damage of a hit                    _hk_post    what a hit leaves behind
#   _hk_tick / _hk_draw   everything timed: ghost-flame, the abilities, their stand-in looks
# The looks are code stand-ins on the light layer until Luna paints them. No text is ever put on screen.
const _NO_BUGS: Array = []
# ONE WEAPON PER HERO (2026-11-30): what the first six lay over their one class's WEAPONS row, by element (the
# second six have HERO_WPN). This is where each hero's ELEMENT lands on the weapon he keeps:
#   ion (Rook's pistol): the energy BUILD-UP his rifle had: every hit on the same bug hits harder (ramp_hit)
#   void (Hollow's launcher): the DRAIN his rifle had: a shell that lands gives him a little health (drain_hit)
#   nightmare (Nyx's rifle): not a stream (Ember has the stream): quick BURSTS of three shade blades; the last
#     blade of every third burst MARKS its bug (every hit on a marked bug is a crit)
const ELEM_WPN := {
	"ion": {"sidearm": {"damage": 0.9, "hit_radius": 24.0, "ramp_hit": 0.05, "ramp_max": 6, "ramp_hold": 1.2}},
	"void": {"heavy": {"drain_hit": 0.004, "damage": 2.4}},   # (LEVELLING 2026-11-30, REVIEW-heroes-twelve.md: the three launchers stood at 93-97% shield where the middle is about 75; the shell was 2.6)
	# the two STREAMS wash THROUGH the first bug and reach a little further (they did the damage but stopped on the front bug and let the line through: Ember 37% shield at stage 45, Frost 23% and two fights lost at stage 40)
	"frost": {"main": {"range": 460.0, "pierce1": 1}},
	"solar": {"main": {"range": 460.0, "pierce1": 1}},
	"scavenger": {"twin": {"damage": 0.64}},   # (Sparks: his welders were the weakest weapon of the twelve in the sweeps, 0.52 a bolt)
	"nightmare": {"main": {"interval": 0.45, "damage": 0.84, "speed": 700.0, "range": 520.0, "hit_radius": 20.0, "frost": false, "burst": 3, "mark_every": 12, "mark_t": 0.3}},
}
const HERO_WPN := {
	"orbit": {   # feathers of light: fast, slim, far
		"sidearm": {"interval": 0.3, "damage": 1.15, "speed": 900.0, "hit_radius": 19.0, "pierce1": 1},   # (a needle goes through one bug: as a plain slow shot it let the base shield fall to nothing at stage 30)
		"twin": {"speed": 700.0, "cross": 0.085},
		# THE SNIPER RIFLE (2026-11-30; it was a thin ray of quick bolts, 0.4 a bolt ten times a second): one round a
		# second through every bug in its line (rail). Shots.shape_of makes it a "lance", not a stream, so none of
		# the stream rules touch it; a level adds to the round, not to the pace (_weapon)
		"main": {"interval": 1.0, "damage": 3.2, "speed": 760.0, "range": 1100.0, "hit_radius": 18.0, "rail": true, "splash": 78.0, "splash_share": 0.95, "ramp_hit": 0.04, "ramp_max": 4, "ramp_hold": 2.6},   # (his FOCUS: a bug he has already hit takes 6% more from each next round, four deep)   # (760 px/s, not faster: a hit is tested once a frame, and at 1100 the round stepped clean over small bugs at 30 frames a second)
		"heavy": {"moon": true, "speed": 640.0, "damage": 2.1, "splash": 62.0},   # (it never misses and always lands on the toughest bug: at 2.7 it cleared stages 20 s faster than any other launcher)
	},
	"gizmo": {   # thrown junk
		"sidearm": {"speed": 480.0, "hit_radius": 26.0, "charge_splash": 44.0},
		"twin": {"damage": 0.5, "spark_every": 0, "rico": 1, "rico_keep": 0.6},
		"main": {"damage": 0.6, "range": 400.0, "coin_every": 16, "jitter": 0.05},
		"heavy": {"gear": 1, "speed": 380.0, "damage": 1.8, "splash": 56.0, "shrap": 6, "scatter": 4, "scatter_dmg": 0.12},   # (signature mode, 2026-11-30: the hopper throws a handful of loose nuts and bolts with every gear; the gear was 2.2 alone)
	},
	"tundra": {   # chunks of ice, heavy and slow
		"sidearm": {"interval": 0.32, "damage": 1.16, "speed": 420.0, "hit_radius": 24.0, "frost": true, "frost_slow": 0.2, "charge_freeze": 0.7},
		"twin": {"damage": 0.44, "speed": 440.0, "splash": 30.0, "splash_share": 0.4},
		"main": {"projectiles": 3, "spread": 0.5, "damage": 0.32, "range": 270.0, "speed": 520.0, "frost_slow": 0.4, "hit_radius": 28.0, "cone_pierce": true},   # (a blizzard blows THROUGH the bugs: at 0.24 a lane, 210 px and stopping on the first bug it lost stages 20 and 30 every time)
		"heavy": {"speed": 300.0, "damage": 2.0, "splash": 62.0, "splash_slow": 0.3, "hit_radius": 34.0, "sz": 1.35, "ring": 8},   # (signature mode, 2026-11-30: a slow, huge shell, a wide blast that chills; it was 380 px/s, 2.4, blast 50)
	},
	"inkwell": {   # ink
		"sidearm": {"damage": 0.8, "speed": 480.0, "hit_radius": 24.0, "splash": 30.0, "splash_share": 0.3, "splash_slow": 0.2},
		"twin": {"damage": 0.56, "puddle_r": 40.0},
		"main": {"damage": 0.5, "range": 460.0, "pierce1": 1, "coat_slow": 0.25, "puddle_every": 10, "puddle_r": 36.0, "puddle_t": 2.2},   # (signature mode, 2026-11-30: every 10th bolt leaves a short-lived puddle of ink that slows)
		"heavy": {"damage": 2.3, "splash": 58.0, "splash_share": 0.45, "pool": 3.5},
	},
	"mirage": {   # foxfire: wisps that curve toward a bug
		"sidearm": {"damage": 0.6, "speed": 470.0, "seek": 2.6, "hit_radius": 20.0, "echo_every": 3, "echo_dmg": 0.5, "echo_ghost": 1.0},   # (signature mode, 2026-11-30: every 3rd shot is fired again by a decoy beside him at 60%; it was 0.76 with no echo)
		"twin": {"damage": 0.5, "weave": true, "seek": 1.6},
		"main": {"damage": 0.46, "range": 420.0, "seek": 1.8, "ghost_t": 1.0},
		"heavy": {"damage": 1.6, "splash": 0.0, "speed": 400.0, "wisps": 3, "wisp_dmg": 0.3},
	},
	"blaze": {   # sun-claws: wide, short
		"sidearm": {"damage": 1.0, "speed": 560.0, "range": 380.0, "hit_radius": 34.0, "claw": 1},
		"twin": {"projectiles": 4, "damage": 0.48, "speed": 560.0, "range": 380.0, "hit_radius": 26.0, "fan": 0.13},   # (signature mode, 2026-11-30: each forearm throws a short, wide fan of two; it was two crossing claws at 0.62, 360 px)
		"main": {"projectiles": 3, "spread": 0.5, "damage": 0.3, "range": 280.0, "speed": 500.0, "hit_radius": 28.0, "cone_pierce": true},
		"heavy": {"sun": true, "speed": 170.0, "damage": 0.55, "splash": 0.0, "sun_r": 62.0, "range": 580.0},
	},
	# WAVE 1 (2026-12-05, REVIEW-new-heroes-wave1.md): one class each (Arsenal.SETS). Not measured yet: each sits by
	# the hero of his class he is most like (Cinder by Hollow's shell, Tusk by Rook's pistol, Prism by Nyx's bursts)
	"cinder": {   # LOBBED FIREBOMBS: up and over the front line, touching nothing, then a burst where they land (_hk_lob)
		"heavy": {"lob": true, "lob_t": 0.6, "interval": 0.62, "damage": 2.2, "splash": 56.0, "splash_share": 0.75, "range": 640.0, "hit_radius": 30.0},
	},
	"tusk": {     # BLUNT ICE SLUGS: short reach, far harder up close (close_k); the charged one shoves its bug back
		"sidearm": {"interval": 0.3, "damage": 1.05, "speed": 560.0, "range": 340.0, "hit_radius": 26.0, "close_k": 0.5, "charge_shove": 28.0},
	},
	"prism": {    # A SPLITTING BEAM: quick bolts; where one strikes it splits into two weaker rays (_hk_refract)
		"main": {"interval": 0.24, "damage": 0.95, "speed": 820.0, "range": 640.0, "hit_radius": 18.0, "frost": false, "refract": 2, "refract_dmg": 0.4},
	},
	# WAVE 1, B (builder B, 2026-12-05): not measured yet either. Arc by Prism's beam, Solstice by Rook's pistol (her
	# motes are the rest of her damage), Berg by Hollow's shell (no blast: his spike runs through the line instead)
	"arc": {      # CHAIN LIGHTNING: one bolt at a time; where it strikes it jumps on to two more enemies (_hk_jumps)
		"main": {"interval": 0.42, "damage": 1.25, "speed": 760.0, "range": 600.0, "hit_radius": 18.0, "frost": false, "chain": 2, "chain_k": 0.45, "chain_r": 150.0},
	},
	"solstice": { # STAR SPARKS: no charged shot; every 5th wakes a MOTE that circles her and fires (_mote_*; 3 at most)
		"sidearm": {"interval": 0.3, "damage": 0.85, "speed": 620.0, "hit_radius": 20.0, "charge": 0, "mote_every": 5, "mote_life": 8.0},
	},
	"berg": {     # ICE SPIKES: a heavy spike that runs through two enemies and chills them; his FROST AURA slows (_aura_*)
		"heavy": {"interval": 0.7, "damage": 2.3, "speed": 460.0, "hit_radius": 24.0, "splash": 0.0, "pierce1": 2, "frost": true, "frost_slow": 0.25},
	},
}
var _hk := ""                 # the hero on duty when he is one of the second six, else ""
var _shot_key := "ion"        # what Shots / WeaponSteps are asked under: his id (second six) or his element
var _far_sight := 0.0         # Orbit: more damage to bugs in the top half of the sky
var _arms := 0.0              # Inkwell: every 4th volley two side shots at this share
var _dodge := 0.0             # Mirage: this share of hits on him miss
var _pride := 0.0             # Blaze: damage per ten kills of the streak
var _sticky := 0.0            # Patch: seconds off the ability cooldown per gem picked up (Heroes.STICKY_S)
# their hero cards (Cards "hero"; _hk_card)
var _far_card := 0
var _close_cd := 0   # Point Blank (any hero): its level
var _far_cd := 0     # Far Reach (any hero): its level
# FIVE-LEVEL TABLES (2026-12-02; index = the card s level, 0 = not taken): Cards.LEVELS says the same in words
const CLOSE_K := [0.0, 0.15, 0.30, 0.45, 0.55, 0.70]      # Point Blank: close bugs take this much more
const FAR_K := [0.0, 0.12, 0.24, 0.36, 0.45, 0.60]        # Far Reach: far bugs take this much more
const ORBIT_K := [0.0, 0.08, 0.16, 0.24, 0.32, 0.45]      # Long Shot (Orbit s card)
const FROST_SLOW := [0.15, 0.15, 0.30, 0.45, 0.50, 0.60]  # Frost Rounds: slow (level 0 = a frost weapon alone)
const MIRROR_BACK := [0.5, 0.65, 0.8, 0.9, 1.0]          # Mirror Shell: share of a stopped shot thrown back (index = level - 1)
const WIND_HP := [0.5, 0.6, 0.75, 0.9, 1.0]               # Second Wind: health it leaves you with (index = level - 1)
var _far_crit := false
var _screw_every := 0
var _screw_rico := false
var _screw_dmg := 0.5
var _paw_every := 0
var _paw_mult := 2.0   # how hard a Heavy Paw shot hits (x3 on the top level)
var _paw_slow := false
var _paw_freeze := false
var _stain := 0.0
var _stain_slow := false
var _stain_blind := false
var _wisp_every := 0
var _wisp_dmg := 0.5
var _wisp_jump := false
var _fury := 0.0
var _fury_shove := false
var _fury_burn := false
# WAVE 1 (2026-12-05): their passives (Heroes._apply_passive), cards and signature tricks
var _blast := 0.0             # Cinder: every blast of his reaches this much further
var _brawl := 0.0             # Tusk: close enemies take this much more
var _facet := 0.0             # Prism: slowed, burning or dazzled enemies take this much more
var _salvo_every := 0         # Salvo (Cinder s card): every Nth shot lobs a second bomb at another enemy
var _salvo_dmg := 0.6
var _salvo_burn := false
var _salvo_full := false      # his signature: second bombs hit as hard as the first
var _brr := 0                 # Snow Tusks (Tusk s card): its level
var _brr_freeze := false      # his signature: close hits freeze now and then
var _split_add := 0           # Split Beam (Prism s card): more rays a split, harder, on through
var _split_k := 1.0
var _split_pierce := false
const BRR_SLOW := [0.0, 0.15, 0.25, 0.25, 0.35, 0.45]   # Snow Tusks: the slow on a close hit (index = level)
const CLOSE_R := 260.0        # "close" for Tusk s passive and card (Point Blank s full range is 170, its edge 280)
const LOB_ARC := 0.75         # how much bigger a lobbed bomb is drawn at the top of its arc
const DAZZLE_T := 0.8         # Prism: a split ray dazzles its enemy this long (it cannot shoot: _hk_blind)
# WAVE 1, B (builder B, 2026-12-05): Arc's chain lightning, Solstice's motes, Berg's frost aura
var _shock := 0.0             # Arc (passive): what his lightning jumps to is slowed this much
var _fork_add := 0            # Forked Bolt (Arc s card): more jumps, harder, further
var _fork_k := 1.0
var _fork_reach := 1.0
var _arc_sig := false         # Thunderhead (his signature): one jump more
var _mote_pow := 0.0          # Solstice (passive): her motes hit this much harder
var _motes: Array = []        # her motes: {slot, t, cd}; never more than _mote_cap (MOTE_CAP, 4 with Star Swarm 3)
var _mote_n := 0              # her shots since the last mote woke
var _mote_every_c := 0        # Star Swarm (her card): every Nth shot wakes one (0 = the weapon s own)
var _mote_rate := 1.0
var _mote_k := 1.0
var _mote_cap := 3
var _mote_jump := false       # Nebula (her signature): a mote s spark jumps to a second enemy
var _aura := 0.0              # Berg (passive): enemies in his frost aura are slowed this much
var _aura_x := 1.0            # Glacial Aura (his card): reach, harm, enemy shots slowed
var _aura_vuln := 0.0
var _aura_shots := false
var _aura_sig_x := 1.0        # Ice Age (his signature): the aura reaches further
var _aura_k := 0.0
const MOTE_CAP := 3           # SUMMONER RULE (Rudy: at most 3-4 alive, cheap to draw on a phone)
const MOTE_CAP_MAX := 4
const MOTE_R := 46.0          # how far from her they circle
const MOTE_EVERY := 0.85      # seconds between a mote s sparks
const MOTE_K := 0.55          # a spark hits for this many of her shots
const MOTE_REACH := 380.0     # how far a mote sees
const BERG_AURA_R := 130.0         # Berg s frost aura
# their signature rings and abilities
var _sig_bonus := 0.0         # Blaze s Corona: his damage for every bug inside the ring
var _sig_cnt := 0
var _sig_n := 0
var _ink_t := 0.0             # Ink Cloud running
var _ink_slow := 0.35
var _ink_vuln := false
var _phantoms := 0            # Mirror Image: how many copies fire beside him
var _hk_ab: Array = []        # timed ability effects: {kind, t, dur, ...}
var _hk_fire_t := -9.0        # when he last fired, and which way (the cone is drawn while he fires)
var _hk_dir := Vector2.UP
var _echo_side := 1.0          # Mirage s Echo Shot: which side the decoy stands on (it swaps), where it last fired from and when
var _echo_at := Vector2.ZERO
var _echo_t := -9.0
var _hk_patch_k := 0.0

func _hk_reset() -> void:
	_close_cd = 0
	_far_cd = 0
	_far_card = 0
	_far_crit = false
	_screw_every = 0
	_screw_rico = false
	_screw_dmg = 0.5
	_paw_every = 0
	_paw_mult = 2.0
	_paw_slow = false
	_paw_freeze = false
	_stain = 0.0
	_stain_slow = false
	_stain_blind = false
	_wisp_every = 0
	_wisp_dmg = 0.5
	_wisp_jump = false
	_fury = 0.0
	_fury_shove = false
	_fury_burn = false
	_salvo_every = 0
	_salvo_dmg = 0.6
	_salvo_burn = false
	_salvo_full = false
	_brr = 0
	_brr_freeze = false
	_split_add = 0
	_split_k = 1.0
	_split_pierce = false
	_fork_add = 0
	_fork_k = 1.0
	_fork_reach = 1.0
	_arc_sig = false
	_motes.clear()
	_mote_n = 0
	_mote_every_c = 0
	_mote_rate = 1.0
	_mote_k = 1.0
	_mote_cap = MOTE_CAP
	_mote_jump = false
	_aura_x = 1.0
	_aura_vuln = 0.0
	_aura_shots = false
	_aura_sig_x = 1.0
	_aura_k = 0.0
	_sig_bonus = 0.0
	_sig_cnt = 0
	_sig_n = 0
	_ink_t = 0.0
	_ink_vuln = false
	_phantoms = 0
	_hk_ab.clear()
	_hk_fire_t = -9.0
	_echo_t = -9.0

func _hk_setup(gs: Dictionary) -> void:
	_hk = _hero_id if HERO_WPN.has(_hero_id) else ""
	_shot_key = Heroes.style_of(_hero_id)
	Shots.set_tint(_shot_key, Skins.shot_tint(_hero_id))   # a look's shot colour (look ladder rung 3): colour only, none yet
	_far_sight = float(gs.get("far_sight", 0.0))
	_arms = float(gs.get("arms", 0.0))
	_dodge = clampf(float(gs.get("dodge", 0.0)), 0.0, 0.5)
	_pride = float(gs.get("pride", 0.0))
	_sticky = float(gs.get("sticky", 0.0))
	_blast = float(gs.get("blast", 0.0))
	_brawl = float(gs.get("brawl", 0.0))
	_facet = float(gs.get("facet", 0.0))
	_shock = clampf(float(gs.get("shock", 0.0)), 0.0, 0.5)
	_mote_pow = float(gs.get("motes", 0.0))
	_aura = clampf(float(gs.get("aura", 0.0)), 0.0, 0.5)

# a plain copy of a shot: none of the special things the weapon put on it
func _hk_plain(b: Dictionary) -> Dictionary:
	var c: Dictionary = b.duplicate(true)
	for k in ["hk", "moon", "ghost", "sun", "gear", "shrapn", "ring", "pool", "wisps", "puddle", "coin", "pin", "weave", "pass_splash", "hunter", "marks", "heal", "mend", "evo", "paw", "shove", "ghost_f", "seek", "rico", "sz",
			"lob", "lob_t", "lob_from", "lob_to", "fire_bomb", "bomblets", "refract", "refract_dmg", "dazzle", "chain", "chain_k", "chain_r"]:   # (wave 1)
		c.erase(k)
	c.chip = []
	c.charged = false
	c.big = false
	c.pierce = false
	c.pierce_left = 0
	c.splash = 0.0
	c.spark = 0
	c.weld = 0
	c.hits = []
	c.tid = -2
	c.col = "cyan"
	return c

func _hk_shot(nb: Dictionary, w: Dictionary, i: int, count: int, dir: Vector2, charged: bool) -> void:
	_hk_fire_t = time_alive
	_hk_dir = dir
	# passives, cards and abilities (kept apart from the weapon so a wingmate could lend them)
	if _pride > 0.0 and _streak >= 10:   # Pride (Blaze): the longer the kill streak, the harder he hits
		nb.dmg = float(nb.dmg) * (1.0 + _pride * float(mini(_streak / 10, 5)))
	if _sig_bonus > 0.0:   # Corona (Blaze s signature)
		nb.dmg = float(nb.dmg) * (1.0 + _sig_bonus)
	if _ult_live > 0.0 and _ult_kind == "watch":   # Night Watch (Orbit): every shot a piercing sure crit
		if not nb.lucky:
			nb.lucky = true
			nb.big = true
			nb.dmg = float(nb.dmg) * _crit_dmg
		if _live_ups >= 3:
			nb["marks"] = 2.0
	if _paw_every > 0 and _shot_n % _paw_every == 0:   # Heavy Paw (Tundra s card)
		nb.dmg = float(nb.dmg) * _paw_mult
		nb.big = true
		nb["paw"] = true
	if _blast > 0.0 and float(nb.get("splash", 0.0)) > 0.0:   # Short Fuse (Cinder): every blast of his reaches further
		nb.splash = float(nb.splash) * (1.0 + _blast)
	if _ult_live > 0.0 and _ult_kind == "kaleido":   # Kaleidoscope (Prism): every hit splits (3; 5 with upgrade 3)
		nb["refract"] = maxi(int(nb.get("refract", 0)), 5 if _live_ups >= 3 else 3)
		nb["refract_dmg"] = maxf(float(nb.get("refract_dmg", 0.0)), 0.45)
	if _hk != "":
		var speed: float = Vector2(nb.vel).length()
		if w.has("cross") and count >= 2:   # a pair that starts apart and crosses
			var side: float = lerpf(-1.0, 1.0, float(i) / float(count - 1))
			nb.pos = Vector2(nb.pos) + dir.orthogonal() * side * 11.0
			nb.vel = dir.rotated(side * float(w.cross)) * speed
		# THE SIGNATURE MODES (2026-11-30): one small twist each on the mode that fits his picture
		if float(w.get("fan", 0.0)) > 0.0 and count >= 2:   # Blaze: each forearm throws a short, wide fan (the first half of the volley from one arm, the rest from the other)
			var n_l: int = (count + 1) / 2
			var arm: float = -1.0 if i < n_l else 1.0
			var m_arm: int = n_l if i < n_l else count - n_l
			var k_arm: int = i if i < n_l else i - n_l
			nb.pos = Vector2(nb.pos) - dir.orthogonal() * arm * 11.0
			nb.vel = dir.rotated(arm * 0.06 + (float(k_arm) - float(m_arm - 1) * 0.5) * float(w.fan)) * speed
		if float(w.get("sz", 1.0)) != 1.0:   # Tundra: a huge shell
			nb["sz"] = float(w.sz)
		if int(w.get("scatter", 0)) > 0 and i == 0:   # Patch: a handful of loose nuts and bolts leaves the hopper with every gear
			if _shot_n % 3 == 0:   # (his element is the collector s: every third gear knocks a coin out of what it hits)
				nb["coin"] = true
			for si in int(w.scatter):
				var jb := _hk_plain(nb)
				jb.vel = dir.rotated(rng.randf_range(-0.34, 0.34)) * speed * rng.randf_range(0.95, 1.3)
				jb.dmg = float(nb.dmg) * float(w.get("scatter_dmg", 0.14))
				jb.r = 15.0
				jb.shape = "pellet" if si % 2 == 0 else "ball"
				jb.splash = 26.0
				jb["splash_share"] = 0.4
				jb["ttl"] = rng.randf_range(0.75, 1.0)
				jb["sn"] = _shot_n * 7 + si
				jb["lane"] = 42
				_shard_q.append(jb)
		if int(w.get("puddle_every", 0)) > 0 and _shot_n % int(w.puddle_every) == 0:   # Inkwell: now and then the jet leaves a short-lived puddle
			nb["puddle"] = true
		if int(w.get("echo_every", 0)) > 0 and _shot_n % int(w.echo_every) == 0:   # Mirage: a decoy beside him fires the shot again
			_echo_side = -_echo_side
			for en in int(w.get("echo_n", 1)):   # (his third shape: a decoy on each side)
				var eb := _hk_plain(nb)
				eb.pos = Vector2(soldier_pos) + Vector2(_echo_side * (58.0 if en == 0 else -58.0), -6.0)
				eb.dmg = float(nb.dmg) * float(w.get("echo_dmg", 0.6))
				eb["seek"] = float(w.get("seek", 0.0)) + 1.5   # (it starts off to the side: it turns a little harder to find the same bug)
				eb["lane"] = 43
				if float(w.get("echo_ghost", 0.0)) > 0.0:   # his element on his one weapon: what the decoy hits keeps burning in ghost-flame
					eb["ghost_f"] = float(w.echo_ghost)
				_shard_q.append(eb)
				_fx_add("impact", Vector2(eb.pos), 20.0, 0.14, rng.randf() * TAU, 1.4, Shots.colours(_shot_key)[1])
				_echo_at = Vector2(eb.pos)
				_echo_t = time_alive
		if w.get("cone_pierce", false):   # a cone (blizzard, heat haze) blows through everything in it
			nb.pierce = true
		# WAVE 1: Cinder's bombs are lobbed; Tusk's charged slug kicks; Prism's beam splits where it strikes
		if w.get("lob", false):
			_hk_lob(nb, Vector2(nb.pos), dir, float(w.get("range", 600.0)), float(w.get("lob_t", 0.6)), -1)
			if int(w.get("fire_every", 0)) > 0 and _shot_n % int(w.fire_every) == 0:
				nb["fire_bomb"] = true
			if int(_steps.get("bomblets", 0)) > 0:
				nb["bomblets"] = int(_steps.bomblets)
		if charged and float(w.get("charge_shove", 0.0)) > 0.0:
			nb["shove"] = float(w.charge_shove)
			if float(_steps.get("slug_freeze", 0.0)) > 0.0:
				nb["pin"] = float(_steps.slug_freeze)
		if int(w.get("refract", 0)) > 0:
			nb["refract"] = maxi(int(nb.get("refract", 0)), int(w.refract) + _split_add)
			nb["refract_dmg"] = maxf(float(nb.get("refract_dmg", 0.0)), float(w.get("refract_dmg", 0.4)))
		# WAVE 1, B: Arc's bolt jumps on; Solstice's every Nth shot wakes a mote; Berg's rime spike freezes what it runs through
		if int(w.get("chain", 0)) > 0:
			nb["chain"] = int(w.chain) + _fork_add + (1 if _arc_sig else 0)
			nb["chain_k"] = float(w.get("chain_k", 0.45)) * _fork_k * (1.0 + float(_steps.get("chain_dmg", 0.0)))
			nb["chain_r"] = float(w.get("chain_r", 150.0)) * _fork_reach
		if int(w.get("mote_every", 0)) > 0 and i == 0:
			_mote_n += 1
			var m_every: int = mini(int(w.mote_every), _mote_every_c) if _mote_every_c > 0 else int(w.mote_every)
			if _mote_n >= m_every:
				_mote_n = 0
				_mote_wake(float(w.get("mote_life", 8.0)))
		if float(w.get("spike_freeze", 0.0)) > 0.0:
			nb["pin"] = float(w.spike_freeze)
		if int(w.get("splinter", 0)) > 0:   # the sniper rifle s third shape: the first bug the round strikes bursts into feathers (_hk_post, as the gear s shrapnel)
			nb["shrapn"] = int(w.splinter)
		if int(w.get("pierce1", 0)) > 0:
			nb.pierce_left = int(nb.pierce_left) + int(w.pierce1)
		if int(w.get("claw", 0)) > 0:   # a claw swipe cuts through
			nb.pierce_left = int(nb.pierce_left) + int(w.claw) + int(_steps.get("claw_add", 0))
		if w.get("moon", false):   # the moon disc: up, a moment hanging, then down on the toughest bug
			nb["hk"] = true
			nb["moon"] = 0.0
			nb["ghost"] = true
			nb.tid = -2
		if charged:
			if float(w.get("charge_splash", 0.0)) > 0.0:
				nb.splash = maxf(float(nb.splash), float(w.charge_splash))
				nb.splash_share = 0.5
			if float(w.get("charge_freeze", 0.0)) > 0.0:
				nb["pin"] = float(w.charge_freeze) + float(_steps.get("pin_add", 0.0))
			if int(_steps.get("charge_coin", 0)) > 0:
				nb["coin"] = true
			if int(_steps.get("charged_wisps", 0)) > 0:
				nb["wisps"] = int(_steps.charged_wisps)
				nb["wisp_dmg"] = 0.3
		if int(w.get("rico", 0)) > 0:   # bolts that bounce on
			nb["rico"] = maxi(int(nb.get("rico", 0)), int(w.rico) + int(_steps.get("rico_add", 0)))
			nb["rico_keep"] = maxf(float(w.get("rico_keep", 0.6)), _rico_keep if _rico_n > 0 else 0.0)
		if _shot_shape == "stream" and int(w.get("coin_every", 0)) > 0:
			if _shot_n % maxi(roundi(float(w.coin_every) / (1.0 + float(_steps.get("coin_x", 0.0)))), 3) == 0:
				nb["coin"] = true
		if float(w.get("jitter", 0.0)) > 0.0:   # rivets rattle out, never quite on one line
			nb.vel = Vector2(nb.vel).rotated(rng.randf_range(-float(w.jitter), float(w.jitter)))
		if int(w.get("rivet_burst", 0)) > 0 and _shot_n % int(w.rivet_burst) == 0:
			nb.splash = 34.0
			nb.splash_share = 0.5
		if int(w.get("gear", 0)) > 0:   # the gear rolls through, then bursts
			nb["gear"] = int(w.gear)
			nb["gear_dmg"] = float(w.get("gear_dmg", 1.0))
			nb["shrapn"] = int(w.get("shrap", 6)) + int(_steps.get("shrap_add", 0))
		if int(w.get("ring", 0)) > 0:
			nb["ring"] = int(w.ring) + int(_steps.get("ring_add", 0))
			nb["ring_pierce"] = bool(w.get("ring_pierce", false))
		if float(w.get("pool", 0.0)) > 0.0:
			nb["pool"] = float(w.pool) + float(_steps.get("pool_add", 0.0))
			nb["pool_r"] = float(w.get("pool_r", 1.0))
			nb["pool_hurt"] = bool(w.get("pool_hurt", false))
		if float(w.get("seek", 0.0)) > 0.0:
			nb["seek"] = maxf(float(nb.get("seek", 0.0)), float(w.seek))
		if w.get("weave", false):
			nb["hk"] = true
			nb["weave"] = -1.0 if i % 2 == 0 else 1.0
		if int(w.get("wisps", 0)) > 0:
			nb["wisps"] = int(w.wisps) + int(_steps.get("wisp_add", 0))
			nb["wisp_dmg"] = float(w.get("wisp_dmg", 0.3))
		if w.get("sun", false):   # the small sun: slow, touches nothing, scorches what it passes
			nb["hk"] = true
			nb["sun"] = true
			nb["ghost"] = true
			nb["tick"] = 0.0
			nb["sun_r"] = float(w.get("sun_r", 62.0)) * (1.0 + float(_steps.get("sun_r_add", 0.0)))
			nb["sun_grow"] = bool(w.get("sun_grow", false))
			nb.big = true
			nb.tid = -2
	# the cards that throw something extra
	if _screw_every > 0 and _shot_n % _screw_every == 0:   # Loose Screws (Gizmo)
		var sb := _hk_plain(nb)
		sb.vel = dir.rotated(rng.randf_range(0.22, 0.5) * (1.0 if rng.randf() < 0.5 else -1.0)) * maxf(Vector2(nb.vel).length(), 440.0)
		sb.dmg = float(nb.dmg) * _screw_dmg
		sb.shape = "ball"
		sb["lane"] = 40
		sb["ttl"] = 1.4
		sb["seek"] = 3.0   # (2026-11-30: a stray bolt flew off at a random angle and mostly missed: the card measured as nothing. Now it leans toward a bug)
		if _screw_rico:
			sb["rico"] = 1
			sb["rico_keep"] = 0.7
		bullets.append(sb)
	if _salvo_every > 0 and _shot_n % _salvo_every == 0 and nb.has("lob"):   # Salvo (Cinder): a second bomb lobbed at another enemy
		var lb := _hk_plain(nb)
		lb.dmg = float(nb.dmg) * (1.0 if _salvo_full else _salvo_dmg)
		lb.splash = float(nb.splash) * 0.85
		lb.shape = "boulder"
		lb["lane"] = 39
		if _salvo_burn:
			lb.burn = true
		_hk_lob(lb, Vector2(nb.pos), dir.rotated(rng.randf_range(-0.35, 0.35)), float(_weapon().get("range", 600.0)), float(_weapon().get("lob_t", 0.6)) * 1.1, int(nb.tid))
		bullets.append(lb)
	if _wisp_every > 0 and _shot_n % _wisp_every == 0:   # Fox Wisps (Mirage)
		var wb := _hk_plain(nb)
		wb.vel = dir.rotated(rng.randf_range(-0.6, 0.6)) * 420.0
		wb.dmg = float(nb.dmg) * _wisp_dmg
		wb.shape = "pellet"
		wb["seek"] = 5.5
		wb["lane"] = 41
		wb["ttl"] = 1.6
		if _wisp_jump:
			wb["rico"] = 1
			wb["rico_keep"] = 0.8
		bullets.append(wb)

# the twin pistols every-3rd trick, per hero (Shots.HERO "trick")
func _hk_trick(nb: Dictionary) -> void:
	match _hk:
		"orbit":
			nb.pierce_left = int(nb.pierce_left) + 1
		"tundra":
			nb["splash_slow"] = 0.3
			nb.frost = true
			nb.fslow = maxf(float(nb.get("fslow", 0.0)), 0.3)
		"inkwell":
			nb["puddle"] = true
		"mirage":
			nb["ghost_f"] = 1.5
		"blaze":
			nb["shove"] = 14.0
			nb.burn = true   # (his element on his one weapon: the claw that shoves also sets its bug alight)

# what rides on a whole volley: Eight Arms, the phantoms of Mirror Image, the second moon
func _hk_volley(origin: Vector2, dir: Vector2, main_nb: Dictionary) -> void:
	if main_nb.is_empty():
		return
	var last: Dictionary = main_nb
	var w: Dictionary = _weapon()
	if w.get("moon2", false) and last.has("moon"):   # Twin moons: a smaller disc for the second toughest bug
		var mb: Dictionary = last.duplicate(true)
		mb.dmg = float(last.dmg) * 0.5
		mb.splash = float(last.splash) * 0.7
		mb.vel = Vector2(last.vel).rotated(0.3)
		mb["moon_pick"] = 1
		mb["lane"] = 46
		mb.big = false
		bullets.append(mb)
	if _arms > 0.0 and _volley_n % 4 == 0:   # Eight Arms (Inkwell): two more shots out to the sides
		for s in [-1.0, 1.0]:
			var sb := _hk_plain(last)
			sb.vel = dir.rotated(s * 0.3) * maxf(Vector2(last.vel).length(), 440.0)
			sb.dmg = float(last.dmg) * _arms
			sb["lane"] = 44 if s < 0.0 else 45
			if String(sb.get("shape", "")) == "stream" or String(sb.get("shape", "")) == "boulder":
				sb.shape = "pellet"
			bullets.append(sb)
	if _phantoms > 0 and _ult_live > 0.0 and _ult_kind == "mirror":   # Mirror Image (Mirage): each copy fires the shot again at half strength
		for p in _phantoms:
			var pb: Dictionary = last.duplicate(true)
			pb.pos = origin + _phantom_off(p)
			pb.dmg = float(last.dmg) * 0.5
			pb.hits = []
			pb["lane"] = 50 + p
			if String(pb.get("shape", "")) == "stream":
				pb.shape = "pellet"
			bullets.append(pb)

func _phantom_off(p: int) -> Vector2:
	return [Vector2(-52.0, 10.0), Vector2(52.0, 10.0), Vector2(0.0, -58.0)][p % 3] + Vector2(sin(time_alive * 3.0 + p * 2.0) * 5.0, cos(time_alive * 2.3 + p) * 4.0)

# A LOBBED BOMB (Cinder, wave 1): it is aimed at a spot, not a line. The spot is the enemy nearest his line of fire
# within reach (where it will be when the bomb comes down), else a point ahead of him. On the way up and over it touches
# nothing ("ghost": it sails over the front line, plates and shields); it is drawn bigger at the top of its arc. Where
# it lands it becomes a short-lived wide shot, so whatever stands there takes the hit and the blast (_hk_move).
# `skip` = an enemy id to pass over (Salvo's second bomb looks for another enemy).
func _hk_lob(b: Dictionary, from: Vector2, dir: Vector2, reach: float, t: float, skip: int) -> void:
	var best = null
	var best_s := INF
	for e in enemies:
		if not _can_hurt(e) or float(e.hp) <= 0.0 or String(e.type) == "crate" or int(e.id) == skip:
			continue
		var v: Vector2 = Vector2(e.pos) - from
		var d: float = v.length()
		if d > reach or d < 40.0:
			continue
		var ang: float = absf(dir.angle_to(v))
		if ang > 0.6:
			continue
		var s: float = ang * 300.0 + d * 0.35   # the nearest to his line of fire first, then the nearest
		if s < best_s:
			best_s = s
			best = e
	var to: Vector2 = from + dir * reach * 0.6
	if best != null:
		to = Vector2(best.pos) + Vector2(best.get("vel", Vector2.ZERO)) * t * 0.8   # where it will be
		b.tid = int(best.id)
	to = Vector2(clampf(to.x, 14.0, FIELD_W - 14.0), clampf(to.y, 24.0, BASE_Y - 60.0))
	b["hk"] = true
	b["lob"] = 0.0
	b["lob_t"] = maxf(t, 0.2)
	b["lob_from"] = from
	b["lob_to"] = to
	b["ghost"] = true
	b.vel = (to - from) / maxf(t, 0.2)
	b["ttl"] = maxf(t, 0.2) + 0.12

# shots that do not fly straight
func _hk_move(b: Dictionary, delta: float) -> void:
	if b.has("lob"):   # Cinder's bomb: up, over, down on its spot (_hk_lob)
		if float(b.lob) == 0.0:   # a copy sent off another way (Split Shot's side shots, Burst Fire's small shells) lands that way, as far
			var path: Vector2 = Vector2(b.lob_to) - Vector2(b.lob_from)
			if Vector2(b.vel).length() > 1.0 and absf(Vector2(b.vel).angle_to(path)) > 0.05:
				var to2: Vector2 = Vector2(b.lob_from) + Vector2(b.vel).normalized() * path.length()
				b.lob_to = Vector2(clampf(to2.x, 14.0, FIELD_W - 14.0), clampf(to2.y, 24.0, BASE_Y - 60.0))
		b.lob = float(b.lob) + delta
		var lk: float = clampf(float(b.lob) / float(b.lob_t), 0.0, 1.0)
		b["sz"] = 1.0 + LOB_ARC * sin(lk * PI)
		if b.get("ghost", false):
			b.vel = (Vector2(b.lob_to) - Vector2(b.lob_from)) / float(b.lob_t)   # (a card that steers shots, Seeker or a hunter, never bends the arc)
		if lk >= 1.0 and b.get("ghost", false):   # it lands: a wide, short-lived shot on the spot
			b.erase("ghost")
			b.pos = Vector2(b.lob_to) - Vector2(b.vel).normalized()   # (the move below puts it back on the spot)
			b.vel = Vector2(b.vel).normalized()
			b.r = maxf(float(b.r), float(b.splash) * 0.55)
			b.ttl = 0.06
			if not _replaying:
				_fx_add("impact", Vector2(b.lob_to), 26.0, 0.18, rng.randf() * TAU, 1.6, Shots.colours(_shot_key)[1])
		return
	if b.has("moon"):
		b.moon = float(b.moon) + delta
		var m: float = float(b.moon)
		if m < 0.5:     # it rises, slowing
			b.vel = Vector2(b.vel) * exp(-3.2 * delta)
		elif m < 0.75:  # and hangs
			b.vel = Vector2(b.vel) * exp(-14.0 * delta)
		else:           # then drops on the toughest bug there is (the second toughest for the small twin moon)
			var best = null
			var second = null
			for e in enemies:
				if not _can_hurt(e) or float(e.hp) <= 0.0 or String(e.type) == "crate" or float(e.pos.y) < 20.0:
					continue
				if best == null or float(e.hp) > float(best.hp):
					second = best
					best = e
				elif second == null or float(e.hp) > float(second.hp):
					second = e
			if int(b.get("moon_pick", 0)) == 1 and second != null:
				best = second
			if best != null:
				var to: Vector2 = Vector2(best.pos) - Vector2(b.pos)
				b.vel = to.normalized() * 820.0
				b.tid = int(best.id)
				if to.length() < float(b.r) + float(best.r) * 0.5 + 14.0:
					b.erase("ghost")   # it has arrived: now it can land
				else:
					b["ghost"] = true
			else:
				b.erase("ghost")
				if Vector2(b.vel).length() < 200.0:
					b.vel = Vector2(0.0, -620.0)   # nothing to drop on: it flies off
	if b.has("weave"):   # two wisps weaving round each other
		var age: float = time_alive - float(b.get("born", time_alive))
		b.pos = Vector2(b.pos) + Vector2(b.vel).orthogonal().normalized() * float(b.weave) * cos(age * 11.0) * 95.0 * delta
	if b.get("sun", false):
		b.tick = float(b.tick) - delta
		if float(b.tick) <= 0.0:
			b.tick = 0.25
			var grow: float = 1.0
			if b.get("sun_grow", false):
				grow += 0.5 * clampf((time_alive - float(b.get("born", time_alive))) / 3.0, 0.0, 1.0)
			for e in enemies:
				if _can_hurt(e) and float(e.hp) > 0.0 and Vector2(e.pos).distance_to(b.pos) < float(b.sun_r) + float(e.r) * 0.5:
					_hk_hurt(e, float(b.dmg) * grow * _elem_mult * (WEAK_MULT if _boss_weak(e) else 1.0), bool(b.get("lucky", false)))
					if e.type != "spore":
						_ignite(e, 0.8, (0.003 if _is_boss(e) else 0.015) * float(e.hp_max))

# a hit of the hero s own that is not a bullet striking (the sun s scorch, an acid pool, an ability)
func _hk_hurt(e: Dictionary, dmg: float, crit: bool = false) -> void:
	if not _can_hurt(e):
		return
	var d: float = _through_shield(e, dmg)
	stat_pilot_dmg += minf(d, maxf(float(e.hp), 0.0))
	_count_dmg("hero", d, e)
	_show_dmg(e, d, crit, _elem_mult)
	e.hp -= d
	e.hit_t = HIT_FLINCH_T * 0.5

# what changes the damage of a hit
func _hk_pre(b: Dictionary, e: Dictionary, dmg: float) -> float:
	if b.get("drone", false) or b.has("src"):
		return dmg
	if _far_sight > 0.0 and float(e.pos.y) < BASE_Y * 0.5:   # Far Sight (Orbit)
		dmg *= 1.0 + _far_sight
	var d: float = soldier_pos.distance_to(e.pos)
	if _close_cd > 0:   # Point Blank: full within 170 px of the hero, nothing past 280
		dmg *= 1.0 + float(CLOSE_K[clampi(_close_cd, 0, 5)]) * clampf((280.0 - d) / 110.0, 0.0, 1.0)
	if _far_cd > 0:     # Far Reach: nothing within 260 px, full from 420
		dmg *= 1.0 + float(FAR_K[clampi(_far_cd, 0, 5)]) * clampf((d - 260.0) / 160.0, 0.0, 1.0)
	if _far_card > 0:   # Long Shot (Orbit s card)
		dmg *= 1.0 + float(ORBIT_K[clampi(_far_card, 0, 5)]) * clampf((d - 120.0) / 200.0, 0.0, 1.0)
		if _far_crit and d > 360.0 and not b.get("lucky", false):
			b.lucky = true
			dmg *= _crit_dmg
	if _fury > 0.0 and d < 210.0:   # Fury (Blaze s card)
		dmg *= 1.0 + _fury
		if _fury_shove and not _is_boss(e):
			e.pos = Vector2(e.pos) + Vector2(0.0, -6.0)
		if _fury_burn and e.type != "spore":
			_ignite(e, 1.5, (0.004 if _is_boss(e) else 0.03) * float(e.hp_max))
	# WAVE 1: Tusk's close-range punch (his slugs, his passive, his card); Prism's facet on a bug that already suffers
	if _facet > 0.0 and (float(e.get("slow_t", 0.0)) > 0.0 or float(e.get("freeze_t", 0.0)) > 0.0 or float(e.get("burn_t", 0.0)) > 0.0
			or float(e.get("mark_t", 0.0)) > 0.0 or float(e.get("blind_until", 0.0)) > time_alive or float(e.get("coat_until", 0.0)) > time_alive or float(e.get("ghost_t", 0.0)) > 0.0):
		dmg *= 1.0 + _facet   # (checked before this hit's own chill or dazzle lands: it rewards what was already there)
	if _aura_vuln > 0.0 and _hk == "berg" and soldier_pos.distance_to(e.pos) < _aura_r():   # Glacial Aura (Berg s card): enemies in it take more
		dmg *= 1.0 + _aura_vuln
	if _hk != "" and float(_weapon().get("close_k", 0.0)) > 0.0:   # Tusk's slugs: up to half again as hard within 140 px
		dmg *= 1.0 + float(_weapon().close_k) * clampf((float(_weapon().get("range", 340.0)) - d) / 200.0, 0.0, 1.0)
	if d < CLOSE_R:
		if _brawl > 0.0:   # Brawler (Tusk's passive)
			dmg *= 1.0 + _brawl
		if _brr > 0:   # Snow Tusks (his card): a close hit chills; a chilled close bug takes more (level 3 and 5)
			if _brr >= 3 and float(e.get("slow_t", 0.0)) > 0.0:
				dmg *= 1.25 if _brr >= 5 else 1.15
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.2)
			e.slow = maxf(float(e.get("slow", 0.0)), float(BRR_SLOW[clampi(_brr, 0, 5)]))
			if _brr_freeze and not _is_boss(e) and rng.randf() < 0.1:   # Iceberg (his signature)
				e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 0.6)
	if float(e.get("coat_until", 0.0)) > time_alive:   # coated in ink: it takes more
		dmg *= 1.0 + float(e.get("coat_amt", 0.0))
	if _ink_t > 0.0 and _ink_vuln:
		dmg *= 1.2
	if b.get("paw", false):   # Heavy Paw
		if not _is_boss(e):
			e.pos = Vector2(e.pos) + Vector2(0.0, -14.0)
			if _paw_freeze:
				e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 0.7)
		if _paw_slow:
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.5)
			e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
	if _hk != "" and String(b.get("shape", "")) == "stream":
		match _stream_fx:
			"focus":   # Orbit s ray: the longer it stays on one bug, the more of its hits are crits
				if time_alive - float(e.get("ramp_at", -9.0)) > 0.6:
					e["ramp"] = 0
				var f: int = int(e.get("ramp", 0))
				if not b.get("lucky", false) and rng.randf() < 0.04 * float(f):
					b.lucky = true
					dmg *= _crit_dmg
				e["ramp"] = mini(f + 1, int(_weapon().get("focus_max", 10)) + int(_steps.get("focus_add", 0)))
				e["ramp_at"] = time_alive
			"haze":    # Blaze s heat: strongest at the barrel
				var hw: Dictionary = _weapon()
				var hk: float = clampf(soldier_pos.distance_to(b.pos) / maxf(float(hw.get("range", 250.0)), 1.0), 0.0, 1.0)
				dmg *= lerpf(1.6 + float(_steps.get("haze_add", 0.0)), 0.55, hk)
				if hw.get("haze_burn", false) and hk < 0.5 and e.type != "spore":
					_ignite(e, 1.2, (0.004 if _is_boss(e) else 0.02) * float(e.hp_max))
	return dmg

# what a hit leaves behind
func _hk_post(b: Dictionary, e: Dictionary, dmg: float) -> void:
	if b.get("drone", false) or b.has("src"):
		return
	var w: Dictionary = _weapon()
	var coat: float = _stain
	if _hk != "" and String(b.get("shape", "")) == "stream":
		match _stream_fx:
			"coat":    # Inkwell s jet
				_hk_coat(e, 0.15 + float(_steps.get("coat_add", 0.0)) + _stain, float(w.get("coat_slow", 0.25)), bool(w.get("coat_blind", false)) or _stain_blind)   # (the stream's own coat already slows 25-40%, above Ink Stain Lv.3's "at least 15%")
				coat = 0.0
			"ghost":   # Mirage s ribbon: the bug keeps burning in ghost-flame
				_hk_ghost(e, float(b.dmg) * 3.0 * (1.0 + float(_steps.get("ghost_add", 0.0))), float(w.get("ghost_t", 1.0)), bool(w.get("ghost_spread", false)))
	if coat > 0.0:   # Ink Stain (card)
		_hk_coat(e, coat, 0.15 if _stain_slow else 0.0, _stain_blind)
	if float(b.get("ghost_f", 0.0)) > 0.0:
		_hk_ghost(e, float(b.dmg) * 0.6, float(b.ghost_f), false)
	if b.get("coin", false):
		_hk_coin(e.pos)
		b.erase("coin")
	if float(b.get("pin", 0.0)) > 0.0 and not _is_boss(e):
		e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), float(b.pin))
	if float(b.get("shove", 0.0)) > 0.0 and not _is_boss(e):
		e.pos = Vector2(e.pos) + Vector2(0.0, -float(b.shove))
	if b.get("puddle", false):
		_hk_patch(b.pos, float(w.get("puddle_r", 40.0)), float(w.get("puddle_t", 2.5)) + float(_steps.get("puddle_add", 0.0)), false)
		b.erase("puddle")
	# WAVE 1: Prism's split and dazzle; Cinder's sticky fire and bomblets
	if float(b.get("dazzle", 0.0)) > 0.0 and not _is_boss(e):
		e["blind_until"] = maxf(float(e.get("blind_until", 0.0)), time_alive + float(b.dazzle))
	if int(b.get("refract", 0)) > 0:
		_hk_refract(b, e)
	if int(b.get("chain", 0)) > 0:   # Arc: the bolt jumps on (once: a copy of it, a twin or a bounce, does not jump again)
		var cn: int = int(b.chain)
		b.erase("chain")
		_hk_jumps(e, cn, float(b.dmg) * float(b.get("chain_k", 0.45)) * _elem_mult, float(b.get("chain_r", 150.0)), "")
	if b.get("fire_bomb", false):
		if _fire_patches.size() < 10:
			_fire_patches.append({"pos": Vector2(b.pos), "life": 2.0, "max": 2.0, "r": maxf(float(b.splash), 40.0) * 0.8, "ph": rng.randf() * TAU})
		b.erase("fire_bomb")
	if int(b.get("bomblets", 0)) > 0:
		_hk_burst_ring(b, e, int(b.bomblets), 0.25, 0.32, "ball", false, false)
		b.erase("bomblets")
	if int(b.get("gear", 0)) > 0 and not _is_boss(e):   # the gear rolls on through this one
		b.gear = int(b.gear) - 1
		b["pass_splash"] = float(b.splash)
		b.splash = 0.0
		if float(b.get("gear_dmg", 1.0)) > 1.0:
			_hk_hurt(e, dmg * (float(b.gear_dmg) - 1.0))
		return
	if int(b.get("shrapn", 0)) > 0:   # ... and bursts into shrapnel on the next
		_hk_burst_ring(b, e, int(b.shrapn), 0.2, 0.4, "ball", false, false)
		b.erase("shrapn")
	if int(b.get("ring", 0)) > 0:     # Tundra s boulder: a ring of icicles
		_hk_burst_ring(b, e, int(b.ring), 0.18, 0.45, "pellet", bool(b.get("ring_pierce", false)), true)
		b.erase("ring")
	if int(b.get("wisps", 0)) > 0:    # Mirage s great wisp: seekers
		var n: int = int(b.wisps)
		for si in n:
			var sb := _hk_plain(b)
			sb.pos = Vector2(e.pos)
			sb.vel = Vector2.UP.rotated((float(si) - float(n - 1) * 0.5) * 0.9) * 400.0
			sb.dmg = float(b.dmg) * float(b.get("wisp_dmg", 0.3))
			sb.hits = [e.id]
			sb.shape = "pellet"
			sb["seek"] = 6.0
			sb["ttl"] = 1.5
			sb["lane"] = 48
			_shard_q.append(sb)
		b.erase("wisps")
	if float(b.get("pool", 0.0)) > 0.0:   # Inkwell s bomb: a pool that slows
		_hk_patch(b.pos, maxf(float(b.splash), 58.0) * 1.25 * float(b.get("pool_r", 1.0)), float(b.pool), bool(b.get("pool_hurt", false)))
		b.erase("pool")

# HERO QUESTS (hero_quests.gd): a hit of the hero s own shot, for the kinds that look at the shot or the kill.
# Ints and floats only: it runs on hits, so it allocates nothing.
func _hq_hit(b: Dictionary, e: Dictionary, dmg: float) -> void:
	if _hq_k == HeroQuests.CODE_STRAY:   # Patch: Loose Screws (lane 40), his gear s loose scrap (lane 47), shrapnel
		var ln: int = int(b.get("lane", 0))
		if ln == 40 or ln == 47 or b.get("shrap", false):
			_hq_n += 1
		return
	if float(e.hp) > 0.0 or float(e.hp) + dmg <= 0.0:
		return   # not the blow that killed it
	match _hq_k:
		HeroQuests.CODE_FAR:
			if soldier_pos.distance_to(e.pos) >= HeroQuests.FAR_PX:
				_hq_n += 1
		HeroQuests.CODE_CLOSE:
			if soldier_pos.distance_to(e.pos) <= HeroQuests.CLOSE_PX:
				_hq_n += 1
		HeroQuests.CODE_WISP:
			_hq_n += 1
		HeroQuests.CODE_AURA:   # Berg: a kill inside his frost aura
			if soldier_pos.distance_to(e.pos) <= _aura_r():
				_hq_n += 1

func _hk_burst_ring(b: Dictionary, e: Dictionary, n: int, share: float, ttl: float, shape: String, pierce: bool, frost: bool) -> void:
	for si in n:
		var sb := _hk_plain(b)
		sb.pos = Vector2(e.pos)
		sb.vel = Vector2.RIGHT.rotated(TAU * float(si) / float(n) + 0.3) * 430.0
		sb.dmg = float(b.dmg) * share
		sb.hits = [e.id]
		sb.shape = shape
		sb["ttl"] = ttl
		sb["lane"] = 47
		sb.frost = frost
		if pierce:
			sb.pierce_left = 1
		_shard_q.append(sb)

# PRISM'S SPLIT (wave 1): where his beam strikes it splits into `refract` weaker rays fanned out ahead of it (never back
# at him), each passing over the bug it split on. A ray DAZZLES what it hits: it cannot shoot for DAZZLE_T (not a boss;
# _hk_blind). His Lv.30 step (refract_deep) lets a ray split once more; Split Beam (his card) adds rays and weight and, at
# level 3 or with his signature, lets the rays fly on through an enemy.
func _hk_refract(b: Dictionary, e: Dictionary) -> void:
	var n: int = int(b.refract)
	b.erase("refract")
	if _hq_k == HeroQuests.CODE_SPLIT:
		_hq_n += 1   # HERO QUESTS: a split (Prism)
	var base_dir: Vector2 = Vector2(b.vel).normalized() if Vector2(b.vel).length() > 1.0 else Vector2.UP
	var fan: float = 0.42 + 0.06 * float(n)
	var deep: bool = int(_steps.get("refract_deep", 0)) > 0 and not b.get("split_ray", false)
	var spd: float = maxf(Vector2(b.vel).length(), 600.0)
	for si in n:
		var sb := _hk_plain(b)
		sb.pos = Vector2(e.pos)
		var off: float = lerpf(-fan, fan, float(si) / float(n - 1)) if n > 1 else 0.0
		sb.vel = base_dir.rotated(off) * spd
		sb.dmg = float(b.dmg) * float(b.get("refract_dmg", 0.4)) * _split_k
		sb.hits = [e.id]
		sb.shape = "pellet"
		sb["ttl"] = 0.45
		sb["lane"] = 38
		sb["dazzle"] = DAZZLE_T
		sb["split_ray"] = true
		if deep:
			sb["refract"] = 2
			sb["refract_dmg"] = 0.5
		if _split_pierce:
			sb.pierce_left = 1
		_shard_q.append(sb)

# ARC'S CHAIN LIGHTNING (wave 1, B): from the enemy struck, the lightning jumps `n` times, each time to the nearest
# enemy within `reach` it has not touched yet. A jump hits for `dmg`, slows (his passive) and, with his Lv.30 step,
# stops its enemy for a moment. `by` = "" for his own shot, else the signature it is counted under.
func _hk_jumps(from_e: Dictionary, n: int, dmg: float, reach: float, by: String) -> void:
	var touched: Array = [int(from_e.id)]
	var at: Vector2 = Vector2(from_e.pos)
	var stun: float = float(_steps.get("chain_stun", 0.0))
	var col: Color = Shots.colours(_shot_key)[1]
	for j in n:
		var best = null
		var bd: float = reach * reach
		for o in enemies:
			if float(o.hp) <= 0.0 or not _can_hurt(o) or String(o.type) == "crate" or touched.has(int(o.id)):
				continue
			var d2: float = Vector2(o.pos).distance_squared_to(at)
			if d2 < bd:
				bd = d2
				best = o
		if best == null:
			break
		touched.append(int(best.id))
		if by != "":
			_hevo_hurt(best, dmg, by)
		else:
			_hk_hurt(best, dmg)
		if _shock > 0.0:
			best.slow_t = maxf(float(best.get("slow_t", 0.0)), 1.0)
			best.slow = maxf(float(best.get("slow", 0.0)), _shock * (0.5 if _is_boss(best) else 1.0))
		if stun > 0.0 and not _is_boss(best):
			best.freeze_t = maxf(float(best.get("freeze_t", 0.0)), stun)
		if _hq_k == HeroQuests.CODE_CHAIN:
			_hq_n += 1   # HERO QUESTS: a jump of his lightning (Arc)
		if not _replaying:
			zaps.append({"a": at, "b": Vector2(best.pos), "life": 0.18, "seed": rng.randf() * 100.0, "col": col})
		at = Vector2(best.pos)

# SOLSTICE'S MOTES (wave 1, B): small spark-orbs that circle her and fire at the nearest enemy. SUMMONER RULE: never
# more than _mote_cap alive (3; 4 with Star Swarm level 3); when one more would wake, the oldest is renewed instead.
# Each is a few circles on the light layer and its spark a short zap, so four cost next to nothing on a phone.
func _mote_wake(life: float) -> void:
	if _motes.size() >= _mote_cap:
		var old: Dictionary = _motes[0]
		for m in _motes:
			if float(m.t) < float(old.t):
				old = m
		old.t = maxf(float(old.t), life)
		return
	var used: Array = []
	for m in _motes:
		used.append(int(m.slot))
	var slot := 0
	while used.has(slot):
		slot += 1
	_motes.append({"slot": slot, "t": life, "cd": 0.35})
	if not _replaying:
		_fx_add("spark", _mote_pos(_motes[-1]), 22.0, 0.25, rng.randf() * TAU, 1.6, Shots.colours(_shot_key)[1])

# where a mote is: four even places round her (its slot), turning slowly, a little above her
func _mote_pos(m: Dictionary) -> Vector2:
	var a: float = time_alive * 1.9 + TAU * float(m.slot) / float(MOTE_CAP_MAX)
	return soldier_pos + Vector2(cos(a) * MOTE_R, sin(a) * MOTE_R * 0.6 - 14.0)

func _mote_tick(delta: float) -> void:
	if _motes.is_empty():
		return
	var fast: bool = _ult_live > 0.0 and _ult_kind == "constel"   # Constellation: twice as fast
	var rate: float = _mote_rate * (1.0 + float(_steps.get("mote_rate", 0.0))) * (2.0 if fast else 1.0)
	var keep: Array = []
	for m in _motes:
		m.t = float(m.t) - delta
		if float(m.t) <= 0.0:
			continue
		m.cd = float(m.cd) - delta * rate
		if float(m.cd) <= 0.0:
			m.cd = MOTE_EVERY
			_mote_zap(_mote_pos(m), fast and _live_ups >= 2)
		keep.append(m)
	_motes = keep

# one mote's spark at the nearest enemy it can see (Nebula: it jumps on to a second at half)
func _mote_zap(from: Vector2, bright: bool) -> void:
	var best = null
	var bd: float = MOTE_REACH * MOTE_REACH
	for e in enemies:
		if float(e.hp) <= 0.0 or not _can_hurt(e) or String(e.type) == "crate" or float(e.pos.y) < 20.0:
			continue
		var d2: float = Vector2(e.pos).distance_squared_to(from)
		if d2 < bd:
			bd = d2
			best = e
	if best == null:
		return
	var dmg: float = _mote_dmg() * (2.0 if bright else 1.0)
	_mote_hit(best, dmg)
	var col: Color = Shots.colours(_shot_key)[1]
	if not _replaying:
		zaps.append({"a": from, "b": Vector2(best.pos), "life": 0.12, "seed": rng.randf() * 100.0, "col": col})
	if _mote_jump:
		_hk_jumps_mote(best, dmg * 0.5)

func _mote_dmg() -> float:
	return _hevo_shot() * MOTE_K * _mote_k * (1.0 + _mote_pow + float(_steps.get("mote_dmg", 0.0))) * _elem_mult

func _mote_hit(e: Dictionary, dmg: float) -> void:
	var was: float = float(e.hp)
	_hk_hurt(e, dmg)
	if _hq_k == HeroQuests.CODE_MOTE and was > 0.0 and float(e.hp) <= 0.0:
		_hq_n += 1   # HERO QUESTS: a kill by one of her motes (Solstice)

func _hk_jumps_mote(from_e: Dictionary, dmg: float) -> void:
	var best = null
	var bd: float = 140.0 * 140.0
	for o in enemies:
		if o == from_e or float(o.hp) <= 0.0 or not _can_hurt(o) or String(o.type) == "crate":
			continue
		var d2: float = Vector2(o.pos).distance_squared_to(from_e.pos)
		if d2 < bd:
			bd = d2
			best = o
	if best == null:
		return
	_mote_hit(best, dmg)
	if not _replaying:
		zaps.append({"a": Vector2(from_e.pos), "b": Vector2(best.pos), "life": 0.12, "seed": rng.randf() * 100.0, "col": Shots.colours(_shot_key)[1]})

# Supernova (Constellation's third upgrade): as it ends, every mote dives at the nearest enemy and bursts
func _mote_supernova() -> void:
	for m in _motes:
		var p: Vector2 = _mote_pos(m)
		var best = null
		var bd: float = MOTE_REACH * MOTE_REACH
		for e in enemies:
			if float(e.hp) <= 0.0 or not _can_hurt(e) or String(e.type) == "crate":
				continue
			var d2: float = Vector2(e.pos).distance_squared_to(p)
			if d2 < bd:
				bd = d2
				best = e
		if best == null:
			continue
		for e in enemies:
			if _can_hurt(e) and String(e.type) != "crate" and Vector2(e.pos).distance_to(best.pos) < 60.0 + float(e.r) * 0.5:
				_ult_hit(e, _hero_unit() * 4.0)
		if not _replaying:
			zaps.append({"a": p, "b": Vector2(best.pos), "life": 0.2, "seed": rng.randf() * 100.0, "col": Shots.colours(_shot_key)[1]})
			_fx_add("nova", Vector2(best.pos), 56.0, 0.3, 0.0, 1.8, Shots.colours(_shot_key)[1])
	_motes.clear()

# BERG'S FROST AURA (wave 1, B): enemies inside it are slowed (his passive; a boss half as much). Glacial Aura (his
# card) widens it, makes it hurt more and, at level 3, slows enemy shots in it; Glacier (his ability) doubles it and
# shatters the enemy shots that enter (a boss's only slow down).
func _aura_r() -> float:
	var r: float = BERG_AURA_R * (1.0 + float(_steps.get("aura_add", 0.0))) * _aura_x * _aura_sig_x
	if _ult_live > 0.0 and _ult_kind == "glacier":
		r *= 2.0
	return r

func _aura_tick(delta: float) -> void:
	var r: float = _aura_r()
	_aura_k -= delta
	if _aura_k <= 0.0 and _aura > 0.0:
		_aura_k = 0.25
		for e in enemies:
			if float(e.hp) <= 0.0 or not _can_hurt(e) or Vector2(e.pos).distance_to(soldier_pos) > r + float(e.r) * 0.5:
				continue
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.4)
			e.slow = maxf(float(e.get("slow", 0.0)), _aura * (0.5 if _is_boss(e) else 1.0))
	var glacier: bool = _ult_live > 0.0 and _ult_kind == "glacier"
	if not glacier and not _aura_shots:
		return
	var keep: Array = []
	var gone := false
	for eb in enemy_bullets:
		var kind := String(eb.get("kind", ""))
		if kind == "lob" or kind == "msl" or Vector2(eb.pos).distance_to(soldier_pos) > r:
			keep.append(eb)
			continue
		if glacier and not eb.get("boss", false):   # Glacier: it turns to ice and falls
			_burst_gone(eb)   # ENEMY STYLES: a rivet of a burst stopped = the whole burst
			gone = true
			if not _replaying:
				sparks.append({"pos": Vector2(eb.pos), "vel": Vector2(rng.randf_range(-40, 40), rng.randf_range(20, 70)), "life": 0.35, "col": Color(0.8, 0.93, 1.0)})
			continue
		if not eb.get("aslow", false):   # slowed once, as it enters
			eb.vel = Vector2(eb.vel) * 0.55
			eb["aslow"] = true
		keep.append(eb)
	if gone:
		enemy_bullets = keep

# Calving (Glacier's third upgrade): as it ends, the ice bursts on everything in the aura
func _glacier_calve() -> void:
	var r: float = _aura_r() * 2.0
	for e in enemies:
		if _can_hurt(e) and String(e.type) != "crate" and Vector2(e.pos).distance_to(soldier_pos) < r + float(e.r) * 0.5:
			_ult_hit(e, _hero_unit() * 5.0)
	if not _replaying:
		_fx_add("nova", soldier_pos, r, 0.45, 0.0, 1.6, Shots.colours(_shot_key)[1])
		shake = maxf(shake, 0.3)

func _hk_coat(e: Dictionary, amt: float, slow: float, blind: bool) -> void:
	if _hq_k == HeroQuests.CODE_COAT and float(e.get("coat_until", 0.0)) <= time_alive:
		_hq_n += 1   # HERO QUESTS: an enemy newly coated (Inkwell)
	e["coat_amt"] = maxf(float(e.get("coat_amt", 0.0)) if float(e.get("coat_until", 0.0)) > time_alive else 0.0, amt)
	e["coat_until"] = time_alive + 2.0
	if slow > 0.0:
		e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.0)
		e.slow = maxf(float(e.get("slow", 0.0)), slow)
	if blind:
		e["blind_until"] = time_alive + 2.0

func _hk_ghost(e: Dictionary, dps: float, t: float, spread: bool) -> void:
	if String(e.type) == "spore":
		return
	e["ghost_t"] = maxf(float(e.get("ghost_t", 0.0)), t)
	e["ghost_dps"] = maxf(float(e.get("ghost_dps", 0.0)), dps * _elem_mult)
	e["ghost_len"] = t
	if spread:
		e["ghost_spread"] = true

# a coin knocked out of a bug (Gizmo): worth a little, more on later stages
func _hk_coin(pos: Vector2) -> void:
	gems.append({"pos": Vector2(pos) + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-8.0, 8.0)), "tier": 0, "coin": true, "life": 16.0,
		"value": 1.0 + stage * 0.2, "vel": Vector2(rng.randf_range(-70.0, 70.0), rng.randf_range(-110.0, -40.0))})

# a patch on the field that slows (ink): at most four, the oldest goes
func _hk_patch(pos: Vector2, r: float, t: float, hurt: bool) -> void:
	_ice_patches.append({"pos": Vector2(pos), "r": r, "t": t, "max": t, "burn": false, "hurt": hurt})
	while _ice_patches.size() > 4:
		_ice_patches.pop_front()

# bugs in an Ink Cloud or coated in blinding ink hold their fire
func _hk_blind(e: Dictionary) -> bool:
	return _ink_t > 0.0 or float(e.get("blind_until", 0.0)) > time_alive

func _hk_card(id: String, lv: int) -> void:
	# (2026-12-02) five levels, the fifth a bigger step; each old top trick is part of the hero's signature now (_fuse)
	var i: int = clampi(lv - 1, 0, 4)
	match id:
		"orbit_sight":
			_far_card = mini(lv, 5)
		"gizmo_scrap":
			_screw_every = [5, 4, 4, 3, 3][i]
			_screw_rico = lv >= 3
			if _sig_id != "sig_gizmo":
				_screw_dmg = 0.75 if lv >= 5 else 0.5
		"tundra_paw":
			_paw_every = [5, 4, 4, 3, 3][i]
			_paw_slow = lv >= 3
			_paw_mult = 3.0 if lv >= 5 else 2.0
		"inkwell_stain":
			_stain = [0.08, 0.16, 0.16, 0.24, 0.34][i]
			_stain_slow = lv >= 3
		"mirage_wisp":
			_wisp_every = [5, 4, 4, 3, 3][i]
			_wisp_dmg = [0.5, 0.5, 0.625, 0.625, 0.75][i]
		"blaze_fury":
			_fury = [0.1, 0.2, 0.2, 0.3, 0.45][i]
			_fury_shove = lv >= 3
		# wave 1 (Cards.LEVELS says the same in words)
		"cinder_salvo":
			_salvo_every = [5, 4, 4, 3, 3][i]
			_salvo_burn = lv >= 3
			_salvo_dmg = 1.0 if lv >= 5 else 0.6
		"tusk_brr":
			_brr = mini(lv, 5)
		"prism_split":
			_split_k = [1.2, 1.2, 1.2, 1.4, 1.4][i]
			_split_add = [0, 1, 1, 1, 2][i]
			_split_pierce = lv >= 3 or _sig_id == "sig_prism"
		"arc_fork":
			_fork_add = [1, 1, 1, 2, 2][i]
			_fork_k = [1.0, 1.2, 1.2, 1.2, 1.4][i]
			_fork_reach = 1.3 if lv >= 3 else 1.0
		"solstice_swarm":
			_mote_every_c = [4, 4, 4, 3, 3][i]
			_mote_rate = 1.0 if lv < 2 else 1.2
			_mote_cap = MOTE_CAP_MAX if lv >= 3 else MOTE_CAP
			_mote_k = 1.4 if lv >= 5 else 1.0
		"berg_cold":
			_aura_x = 1.3 if lv >= 4 else 1.15
			_aura_vuln = [0.0, 0.1, 0.1, 0.1, 0.25][i]
			_aura_shots = lv >= 3
# THE SIGNATURE RINGS (sig_<hero>): called for every bug inside the ring, twice a second
func _hk_sig(e: Dictionary) -> void:
	_sig_cnt += 1
	match _hk:
		"orbit":    # Eclipse: pushed back up the sky
			if not _is_boss(e):
				e.pos = Vector2(e.pos) + Vector2(0.0, -18.0)
			_hevo_hurt(e, _hero_unit() * 0.1, _sig_id)
		"gizmo":    # Scrap Halo: whirling scrap, and a coin now and then
			_hevo_hurt(e, _hero_unit() * 0.25, _sig_id)
			if rng.randf() < 0.12:
				_hk_coin(e.pos)
		"tundra":   # Permafrost: cold, and every two seconds frozen solid
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.7)
			e.slow = maxf(float(e.get("slow", 0.0)), 0.3)
			if _sig_n % 4 == 3 and not _is_boss(e):
				e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 0.7)
		"inkwell":  # Deep Ink: coated
			_hk_coat(e, 0.15, 0.25, false)
		"cinder":   # Bombardment: set smouldering
			if e.type != "spore":
				_ignite(e, 1.0, (0.003 if _is_boss(e) else 0.015) * float(e.hp_max))
		"tusk":     # Iceberg: shoved back and chilled
			if not _is_boss(e):
				e.pos = Vector2(e.pos) + Vector2(0.0, -12.0)
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.7)
			e.slow = maxf(float(e.get("slow", 0.0)), 0.25)
		"prism":    # Spectrum: dazzled
			if not _is_boss(e):
				e["blind_until"] = maxf(float(e.get("blind_until", 0.0)), time_alive + 0.7)
		"arc", "solstice", "berg":   # Thunderhead: shocked; Nebula: starlight; Ice Age: chilled (all three slow)
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.7)
			e.slow = maxf(float(e.get("slow", 0.0)), 0.3 if _hk == "berg" else 0.25)

func _hk_sig_end(near) -> void:
	_sig_n += 1
	if _hk == "blaze":   # Corona: every bug in the ring makes him hit harder
		_sig_bonus = minf(0.05 * float(_sig_cnt), 0.25)
	elif _hk == "mirage" and near != null:   # Fox Lights: a seeker for the nearest bug in the ring
		bullets.append({"pos": Vector2(soldier_pos), "vel": (Vector2(near.pos) - soldier_pos).normalized().rotated(rng.randf_range(-0.5, 0.5)) * 420.0, "dmg": _hero_unit() * 0.9, "r": 16.0, "tid": int(near.id), "col": "cyan",
			"big": false, "pierce": false, "hits": [], "spark": 0, "pierce_left": 0, "frost": false, "rail": false, "lucky": false, "shape": "pellet", "sn": _sig_n, "born": time_alive, "lane": 49,
			"seek": 6.0, "ttl": 1.2, "evo": _sig_id})
	_sig_cnt = 0

# THE ABILITIES
func _hk_ability(hid: String, ups: int, base: float, assist: bool) -> void:
	match hid:
		"orbit":    # Night Watch: every shot a piercing sure-crit ray (6 s; 8 with 1; harder with 2; they mark with 3)
			_ult_live = 8.0 if ups >= 1 else 6.0
			_ult_kind = "watch"
			_live_ups = ups
		"gizmo":    # Junk Storm: scrap rains over the whole sky (4 s; 6 with 1; harder with 2; coins with 3)
			var jt: float = (6.0 if ups >= 1 else 4.0) * _ab_long(hid, assist)
			_hk_ab.append({"kind": "junk", "t": jt, "dur": jt, "k": 0.0, "dmg": base * (1.3 if ups >= 2 else 1.0), "coins": ups >= 3, "drops": []})
		"tundra":   # Avalanche: a wall of snow sweeps up the sky (further with 1; harder with 2; a lasting slow with 3)
			_hk_ab.append({"kind": "wall", "t": 0.7, "dur": 0.7, "shove": 180.0 if ups >= 1 else 120.0, "dmg": base * (6.0 if ups >= 2 else 3.0), "slow": ups >= 3, "hits": {}})
		"inkwell":  # Ink Cloud: bugs cannot shoot and are slowed (4 s; 6 with 1; slower with 2; they take more with 3)
			_ink_t = (6.0 if ups >= 1 else 4.0) * _ab_long(hid, assist)
			_ink_slow = 0.6 if ups >= 2 else 0.35
			_ink_vuln = ups >= 3
			_hk_ab.append({"kind": "ink", "t": _ink_t, "dur": _ink_t})
		"mirage":   # Mirror Image: two phantom copies fire beside him (6 s; 8 with 1; harder with 2; a third with 3)
			if not assist or _ult_live <= 0.0:   # (as a wingmate too, unless the hero on duty has a timed move of his own running: it used to do nothing at all)
				_ult_live = 8.0 if ups >= 1 else 6.0
				_ult_kind = "mirror"
				_live_ups = ups
				_phantoms = 3 if ups >= 3 else 2
		"blaze":    # Roar: shoved back, stunned, set alight (a longer stun with 1; a hotter fire with 2; a blow with 3)
			for e in enemies:
				if not _can_hurt(e) or String(e.type) == "crate":
					continue
				if ups >= 3:
					_ult_hit(e, base * 3.0)
				if not _is_boss(e):
					e.pos = Vector2(e.pos) + Vector2(0.0, -minf(90.0, maxf(float(e.pos.y) - 30.0, 0.0)))
					e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), (2.5 if ups >= 1 else 1.5) * _ab_long(hid, assist))
				if e.type != "spore":
					_ignite(e, 4.0 * _ab_long(hid, assist), (0.007 if _is_boss(e) else 0.07) * float(e.hp_max) * (2.0 if ups >= 2 else 1.0))   # (a boss 0.015 until 2026-12-02: Blaze killed bosses in 40-60% of the median time, REVIEW-heroes-balance.md)
			_hk_ab.append({"kind": "roar", "t": 0.6, "dur": 0.6})
		# WAVE 1 (2026-12-05)
		"cinder":   # Carpet Bomb: a string of firebombs on the enemies (8; 12 with 1; twice as hard with 2; burning ground with 3)
			var nb_n: int = 12 if ups >= 1 else 8
			var targets: Array = enemies.filter(func(x): return _can_hurt(x) and float(x.hp) > 0.0 and String(x.type) != "crate" and float(x.pos.y) > 30.0)
			var drops: Array = []
			for i in nb_n:
				var at := Vector2(FIELD_W * (0.12 + 0.76 * float(i) / float(nb_n - 1)), BASE_Y * rng.randf_range(0.25, 0.55))
				if not targets.is_empty():
					at = Vector2(targets[(i * 7 + rng.randi() % 5) % targets.size()].pos)
				at += Vector2(rng.randf_range(-22.0, 22.0), rng.randf_range(-22.0, 22.0))
				var t0: float = 0.4 + 0.09 * float(i)
				drops.append({"pos": at, "t": t0, "t0": t0, "done": false})
			var bt: float = 0.4 + 0.09 * float(nb_n) + 0.3
			_hk_ab.append({"kind": "bombs", "t": bt, "dur": bt, "drops": drops, "dmg": base * (6.0 if ups >= 2 else 3.0), "napalm": ups >= 3, "burn": 3.0 * _ab_long(hid, assist)})
		"tusk":     # Tusk Charge: an icy barge up his lane (wider with 1; twice as hard with 2; a 2 s freeze with 3)
			_hk_ab.append({"kind": "barge", "t": 0.55, "dur": 0.55, "x": soldier_pos.x, "y0": soldier_pos.y, "half": 105.0 if ups >= 1 else 70.0,
				"dmg": base * (8.0 if ups >= 2 else 4.0), "stun": (2.0 if ups >= 3 else 1.0) * _ab_long(hid, assist), "hits": {}})
		"prism":    # Kaleidoscope: every hit splits (5 s; 7 with 1; harder with 2; into 5 with 3)
			if not assist or _ult_live <= 0.0:
				_ult_live = 7.0 if ups >= 1 else 5.0
				_ult_kind = "kaleido"
				_live_ups = ups
		# WAVE 1, B (builder B, 2026-12-05)
		"arc":      # Storm Net: lightning nets the nearest enemies and holds them (10; 14 with 1; twice as hard with 2; held 3.5 s with 3)
			var pool: Array = enemies.filter(func(x): return _can_hurt(x) and float(x.hp) > 0.0 and String(x.type) != "crate")
			pool.sort_custom(func(a, b): return Vector2(a.pos).distance_squared_to(soldier_pos) < Vector2(b.pos).distance_squared_to(soldier_pos))
			var hold: float = (3.5 if ups >= 3 else 2.0) * _ab_long(hid, assist)
			var net: Array = []
			for i in mini(pool.size(), 14 if ups >= 1 else 10):
				var o: Dictionary = pool[i]
				_ult_hit(o, base * (10.0 if ups >= 2 else 5.0))
				if _is_boss(o):
					o.slow_t = maxf(float(o.get("slow_t", 0.0)), hold)
					o.slow = maxf(float(o.get("slow", 0.0)), 0.4)
				else:
					o.freeze_t = maxf(float(o.get("freeze_t", 0.0)), hold)
				net.append(o)
			if not net.is_empty():
				_hk_ab.append({"kind": "net", "t": hold, "dur": hold, "net": net})
		"solstice": # Constellation: every mote she can hold wakes at once and fires twice as fast (6 s; 8 with 1; twice as hard with 2; they burst at the end with 3)
			if not assist or _ult_live <= 0.0:
				_ult_live = 8.0 if ups >= 1 else 6.0
				_ult_kind = "constel"
				_live_ups = ups
			for m in _motes:
				m.t = maxf(float(m.t), _ult_live + 0.5)
			while _motes.size() < _mote_cap:
				_mote_wake(_ult_live + 0.5)
		"berg":     # Glacier: his aura doubles and enemy shots in it shatter (5 s; 7 with 1; a freeze as it starts with 2; it bursts at the end with 3)
			if not assist or _ult_live <= 0.0:
				_ult_live = 7.0 if ups >= 1 else 5.0
				_ult_kind = "glacier"
				_live_ups = ups
			if ups >= 2:
				var fr: float = _aura_r()
				for e in enemies:
					if not _can_hurt(e) or String(e.type) == "crate" or Vector2(e.pos).distance_to(soldier_pos) > fr + float(e.r) * 0.5:
						continue
					if _is_boss(e):
						e.slow_t = maxf(float(e.get("slow_t", 0.0)), 2.0)
						e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
					else:
						e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 2.0 * _ab_long(hid, assist))

func _hk_tick(delta: float) -> void:
	# ghost-flame (Mirage): a pale fire that keeps eating after the shot has gone
	for e in enemies:
		var gt: float = float(e.get("ghost_t", 0.0))
		if gt <= 0.0:
			continue
		e.ghost_t = gt - delta
		if not _can_hurt(e) or float(e.hp) <= 0.0:
			continue
		var gd: float = float(e.get("ghost_dps", 0.0)) * delta
		e.hp -= gd
		stat_pilot_dmg += gd
		_count_dmg("hero", gd, e)
		_show_dmg(e, gd, false, _elem_mult)
		if float(e.ghost_t) <= 0.0:
			e.ghost_dps = 0.0
		if rng.randf() < delta * 9.0:
			sparks.append({"pos": Vector2(e.pos) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8)), "vel": Vector2(rng.randf_range(-20, 20), rng.randf_range(-80, -30)), "life": 0.4, "col": Shots.colours(_shot_key)[1]})
		if float(e.hp) <= 0.0 and e.get("ghost_spread", false):   # Will-o -the-wisp: it passes to the nearest bug
			var nxt = null
			for o in enemies:
				if o != e and float(o.hp) > 0.0 and _can_hurt(o) and float(o.get("ghost_t", 0.0)) <= 0.0 and Vector2(o.pos).distance_to(e.pos) < 120.0 and (nxt == null or Vector2(o.pos).distance_to(e.pos) < Vector2(nxt.pos).distance_to(e.pos)):
					nxt = o
			if nxt != null:
				nxt["ghost_t"] = float(e.get("ghost_len", 1.0)) + 0.5
				nxt["ghost_dps"] = float(e.get("ghost_dps", 0.0)) if float(e.get("ghost_dps", 0.0)) > 0.0 else _hevo_shot() * 2.0
				nxt["ghost_len"] = float(e.get("ghost_len", 1.0))
				nxt["ghost_spread"] = true
				zaps.append({"a": Vector2(e.pos), "b": Vector2(nxt.pos), "life": 0.14, "seed": rng.randf() * 100.0, "col": Shots.colours(_shot_key)[1]})
			e["ghost_spread"] = false
	# an acid pool (Inkwell s launcher, third shape) hurts what stands in it
	_hk_patch_k -= delta
	if _hk_patch_k <= 0.0:
		_hk_patch_k = 0.3
		for p in _ice_patches:
			if not p.get("hurt", false):
				continue
			for e in enemies:
				if Vector2(e.pos).distance_to(p.pos) < float(p.r) + float(e.r) * 0.5:
					_hk_hurt(e, _hevo_shot() * 0.12 * _elem_mult)
	if _ult_live <= 0.0 and _ult_kind == "constel" and _live_ups >= 3:
		_mote_supernova()   # Supernova (Solstice)
	if _ult_live <= 0.0 and _ult_kind == "glacier" and _live_ups >= 3:
		_glacier_calve()    # Calving (Berg)
	if _ult_live <= 0.0 and (_ult_kind == "watch" or _ult_kind == "mirror" or _ult_kind == "kaleido" or _ult_kind == "constel" or _ult_kind == "glacier"):
		_ult_kind = ""
		_phantoms = 0
	# WAVE 1, B: Solstice's motes fire; Berg's aura slows
	_mote_tick(delta)
	if _hk == "berg" and pilot_hp > 0.0:
		_aura_tick(delta)
	# Ink Cloud: everything in the sky is slowed (a boss less)
	if _ink_t > 0.0:
		_ink_t -= delta
		for e in enemies:
			e.slow_t = maxf(float(e.get("slow_t", 0.0)), 0.25)
			e.slow = maxf(float(e.get("slow", 0.0)), 0.2 if _is_boss(e) else _ink_slow)
	if _hk_ab.is_empty():
		return
	var keep: Array = []
	for a in _hk_ab:
		a.t = float(a.t) - delta
		match String(a.kind):
			"junk":
				a.k = float(a.k) - delta
				for dr in a.drops:
					dr.t = float(dr.t) - delta
				a.drops = Array(a.drops).filter(func(x): return float(x.t) > 0.0)
				if float(a.k) <= 0.0 and float(a.t) > 0.0:
					a.k = 0.2
					var pool: Array = enemies.filter(func(e): return _can_hurt(e) and float(e.hp) > 0.0 and String(e.type) != "crate")
					for n in mini(3, pool.size()):
						var e: Dictionary = pool[rng.randi() % pool.size()]
						_ult_hit(e, float(a.dmg) * 0.9)
						a.drops.append({"pos": Vector2(e.pos), "t": 0.25, "seed": rng.randi() % 100})
						if a.coins and rng.randf() < 0.35:
							_hk_coin(e.pos)
					for n in 2:   # pieces that miss, for the look of a storm
						a.drops.append({"pos": Vector2(rng.randf_range(20.0, FIELD_W - 20.0), rng.randf_range(80.0, BASE_Y - 140.0)), "t": 0.25, "seed": rng.randi() % 100})
			"wall":
				var wy: float = lerpf(BASE_Y - 60.0, -40.0, clampf(1.0 - float(a.t) / float(a.dur), 0.0, 1.0))
				for e in enemies:
					if a.hits.has(e.id) or float(e.pos.y) < wy or not _can_hurt(e) or String(e.type) == "crate":
						continue
					a.hits[e.id] = true
					_ult_hit(e, float(a.dmg))
					if not _is_boss(e):
						e.pos = Vector2(e.pos) + Vector2(0.0, -minf(float(a.shove), maxf(float(e.pos.y) - 30.0, 0.0)))
					if a.slow:
						e.slow_t = maxf(float(e.get("slow_t", 0.0)), 4.0)
						e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
			"bombs":   # Carpet Bomb (Cinder): each bomb comes down on its spot and bursts
				for dr in a.drops:
					if dr.done:
						continue
					dr.t = float(dr.t) - delta
					if float(dr.t) > 0.0:
						continue
					dr.done = true
					for e in enemies:
						if not _can_hurt(e) or String(e.type) == "crate" or Vector2(e.pos).distance_to(dr.pos) > float(a.get("r", 70.0)) + float(e.r) * 0.5:
							continue
						if a.has("by"):   # his signature's bomb: counted under it
							_hevo_hurt(e, float(a.dmg) * _elem_mult, String(a.by))
						else:
							_ult_hit(e, float(a.dmg))
						if e.type != "spore":
							_ignite(e, float(a.burn), (0.004 if _is_boss(e) else 0.04) * float(e.hp_max))
					if a.napalm and _fire_patches.size() < 10:
						_fire_patches.append({"pos": Vector2(dr.pos), "life": 2.5, "max": 2.5, "r": 50.0, "ph": rng.randf() * TAU})
					if not _replaying:
						_fx_add("nova", Vector2(dr.pos), 70.0, 0.35, 0.0, 1.8, Shots.colours("cinder")[1])
						_shot_bits(Vector2(dr.pos), 4, 160.0)
						Sfx.play("boom", rng.randf_range(1.05, 1.25))
						shake = maxf(shake, 0.15)
			"barge":   # Tusk Charge (Tusk): an icy front runs up his lane; what it meets is knocked back, stunned and hit
				var fy: float = lerpf(float(a.y0) - 30.0, -40.0, clampf(1.0 - float(a.t) / float(a.dur), 0.0, 1.0))
				for e in enemies:
					if a.hits.has(e.id) or not _can_hurt(e) or String(e.type) == "crate":
						continue
					if float(e.pos.y) < fy or float(e.pos.y) > float(a.y0) + 20.0 or absf(float(e.pos.x) - float(a.x)) > float(a.half) + float(e.r) * 0.5:
						continue
					a.hits[e.id] = true
					if a.has("by"):   # his signature's barge: counted under it
						_hevo_hurt(e, float(a.dmg) * _elem_mult, String(a.by))
					else:
						_ult_hit(e, float(a.dmg))
					if _is_boss(e):
						e.slow_t = maxf(float(e.get("slow_t", 0.0)), 2.0)
						e.slow = maxf(float(e.get("slow", 0.0)), 0.4)
					else:
						e.pos = Vector2(e.pos) + Vector2(0.0, -minf(110.0, maxf(float(e.pos.y) - 30.0, 0.0)))
						e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), float(a.stun))
		if float(a.t) > 0.0:
			keep.append(a)
	_hk_ab = keep

# STAND-IN LOOKS on the light layer (no art yet): the cone of a blizzard / heat-haze rifle, ghost-flame
# and ink on the bugs, the abilities, the phantoms
func _hk_draw() -> void:
	if _hk == "" and _hk_ab.is_empty() and _phantoms == 0 and not (_ult_live > 0.0 and _ult_kind == "watch"):   # (a Night Watch from Orbit as the wingmate is live while one of the first six is on duty: its ring is drawn)
		return
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_sigp_draw_fx()   # SIGNATURE POWERS: Mirage's fox-fire copy
	var cols: Array = Shots.colours(_shot_key)
	var core: Color = cols[0]
	var glow: Color = cols[1]
	if _shot_shape == "stream" and Shots.stream_look(_shot_key) == "cone" and time_alive - _hk_fire_t < 0.16 and not picking:
		var w: Dictionary = _weapon()
		Shots.draw_cone(_fx, _muzzle_at(-2), _hk_dir, float(w.get("spread", 0.5)) * 0.5 + 0.12, float(w.get("range", 230.0)) * 1.05, _shot_key, time_alive)
	if _shot_shape == "stream" and Shots.stream_look(_shot_key) == "ray" and time_alive - _hk_fire_t < 0.4 and not picking:   # it lingers a moment after the last shot (AUTO fires in short bursts: a ray that blinked off between them read as nothing)
		Shots.draw_ray(_fx, _muzzle_at(-2), _hk_dir, float(_weapon().get("range", 600.0)), _shot_key, time_alive, clampf(1.0 - (time_alive - _hk_fire_t - 0.12) / 0.28, 0.0, 1.0))
	if _hk == "blaze" and time_alive - _hk_fire_t < 0.13 and not picking and float(_weapon().get("fan", 0.0)) > 0.0:   # Flame Fans: a short cone of fire from each blaster as he fires (two guns: one cone per barrel; one gun: both cones from it, a hair apart)
		var fw: Dictionary = _weapon()
		var two_guns: bool = HeroFight.wclass() == "twin"
		for fs in [-1.0, 1.0]:
			var fan_from: Vector2 = _muzzle_at(0 if fs > 0.0 else 1) if two_guns else _muzzle_at(-2) - _hk_dir.orthogonal() * fs * 11.0
			Shots.draw_cone(_fx, fan_from, _hk_dir.rotated(fs * 0.06), float(fw.fan) * 0.5 + 0.14, float(fw.get("range", 300.0)) * 0.9, _shot_key, time_alive + fs)
	if time_alive - _echo_t < 0.3 and not picking:   # Echo Shot: the decoy that fired, a shape of light fading out (the look of the Mirror Image phantoms)
		var ea: float = 1.0 - (time_alive - _echo_t) / 0.3
		if not _hk_phantom_pic(_echo_at, ea, 0):
			_fx.draw_circle(_echo_at, 18.0, Color(glow, 0.16 * ea))
			_fx.draw_colored_polygon(PackedVector2Array([_echo_at + Vector2(0, -20), _echo_at + Vector2(11, -4), _echo_at + Vector2(7, 16), _echo_at + Vector2(-7, 16), _echo_at + Vector2(-11, -4)]), Color(glow, 0.5 * ea))
			_fx.draw_colored_polygon(PackedVector2Array([_echo_at + Vector2(-9, -15), _echo_at + Vector2(-5, -28), _echo_at + Vector2(-1, -17)]), Color(core, 0.6 * ea))
			_fx.draw_colored_polygon(PackedVector2Array([_echo_at + Vector2(9, -15), _echo_at + Vector2(5, -28), _echo_at + Vector2(1, -17)]), Color(core, 0.6 * ea))
	for e in enemies:
		if float(e.get("ghost_t", 0.0)) > 0.0:   # ghost-flame: two pale tongues over the bug
			for i in 2:
				var fx: float = (float(i) - 0.5) * float(e.r) * 0.7
				var fh: float = float(e.r) * (0.9 + 0.3 * sin(time_alive * 19.0 + float(e.ph) + i * 2.0))
				var fp: Vector2 = Vector2(e.pos) + Vector2(fx, -float(e.r) * 0.2)
				_fx.draw_colored_polygon(PackedVector2Array([fp + Vector2(-4.0, 0.0), fp + Vector2(sin(time_alive * 13.0 + i) * 3.0, -fh), fp + Vector2(4.0, 0.0)]), Color(glow, 0.55))
		if float(e.get("coat_until", 0.0)) > time_alive:   # coated: drops of ink round it
			for i in 4:
				var ia: float = time_alive * 1.6 + float(e.ph) + i * 1.5708
				_fx.draw_circle(Vector2(e.pos) + Vector2(cos(ia), sin(ia) * 0.7) * float(e.r) * 0.85, 2.4, Color(glow, 0.7))
	for p in _phantoms:   # Mirror Image: phantoms beside him (a shape of light, not his picture)
		if _ult_kind != "mirror":
			break
		var pp: Vector2 = soldier_pos + _phantom_off(p)
		var pa: float = 0.5 + 0.2 * sin(time_alive * 9.0 + p)
		if _hk_phantom_pic(pp, pa, p):
			continue
		_fx.draw_circle(pp, 20.0, Color(glow, 0.14 * pa))
		_fx.draw_colored_polygon(PackedVector2Array([pp + Vector2(0, -20), pp + Vector2(11, -4), pp + Vector2(7, 16), pp + Vector2(-7, 16), pp + Vector2(-11, -4)]), Color(glow, 0.5 * pa))
		_fx.draw_colored_polygon(PackedVector2Array([pp + Vector2(-9, -15), pp + Vector2(-5, -28), pp + Vector2(-1, -17)]), Color(core, 0.6 * pa))
		_fx.draw_colored_polygon(PackedVector2Array([pp + Vector2(9, -15), pp + Vector2(5, -28), pp + Vector2(1, -17)]), Color(core, 0.6 * pa))
	if _hk == "cinder" and not picking:   # Cinder's bombs in the air: a faint ring where each will land
		for bl in bullets:
			if bl.get("ghost", false) and bl.has("lob"):
				var lk: float = clampf(float(bl.lob) / float(bl.lob_t), 0.0, 1.0)
				_fx.draw_arc(Vector2(bl.lob_to), float(bl.splash) * (1.1 - 0.4 * lk), 0.0, TAU, 20, Color(glow, 0.18 + 0.3 * lk), 1.4, true)
	if _ult_live > 0.0 and _ult_kind == "kaleido":   # Kaleidoscope: a ring of turning facets round him, every colour
		for i in 8:
			var fa: float = time_alive * 1.8 + TAU * float(i) / 8.0
			var fp: Vector2 = soldier_pos + Vector2(cos(fa), sin(fa) * 0.8) * 40.0
			var fc := Color.from_hsv(fposmod(float(i) / 8.0 + time_alive * 0.2, 1.0), 0.5, 1.0)
			_fx.draw_colored_polygon(PackedVector2Array([fp + Vector2(0, -7), fp + Vector2(4, 0), fp + Vector2(0, 7), fp + Vector2(-4, 0)]), Color(fc, 0.75))
	# WAVE 1, B stand-ins (light only, until Luna paints them): Berg's frost aura, Solstice's motes
	if _hk == "berg" and pilot_hp > 0.0 and not picking:
		var ar: float = _aura_r()
		var gl: bool = _ult_live > 0.0 and _ult_kind == "glacier"
		_fx.draw_circle(soldier_pos, ar, Color(glow, 0.09 if gl else 0.05))
		_fx.draw_arc(soldier_pos, ar, 0.0, TAU, 40, Color(core, 0.5 if gl else 0.22), 2.0 if gl else 1.2, true)
		for i in 6:   # frost motes drifting round the edge
			var fa: float = time_alive * 0.5 + TAU * float(i) / 6.0
			_fx.draw_circle(soldier_pos + Vector2(cos(fa), sin(fa)) * ar * (0.88 + 0.06 * sin(time_alive * 2.0 + i)), 2.2, Color(core, 0.45))
	if not _motes.is_empty() and not picking:
		var bright: bool = _ult_live > 0.0 and _ult_kind == "constel"
		for m in _motes:
			var mp: Vector2 = _mote_pos(m)
			var ma: float = clampf(float(m.t) * 2.0, 0.0, 1.0)   # it fades in its last half second
			var pulse: float = 0.85 + 0.15 * sin(time_alive * 9.0 + float(m.slot) * 1.7)
			_fx.draw_circle(mp, (12.0 if bright else 9.0) * pulse, Color(glow, 0.22 * ma))
			_fx.draw_line(mp + Vector2(-7.0, 0.0), mp + Vector2(7.0, 0.0), Color(core, 0.55 * ma), 1.2)
			_fx.draw_line(mp + Vector2(0.0, -7.0), mp + Vector2(0.0, 7.0), Color(core, 0.55 * ma), 1.2)
			_fx.draw_circle(mp, 3.6, Color(core, 0.95 * ma))
	if _ult_live > 0.0 and _ult_kind == "watch":   # Night Watch: a ring of moonlight round him
		var wr: float = 34.0 + 2.0 * sin(time_alive * 8.0)
		var wpic: Array = _ab_pic("night_watch_ring")
		if wpic.is_empty():
			_fx.draw_arc(soldier_pos, wr, 0.0, TAU, 32, Color(core, 0.55), 1.6, true)
		else:   # her ring, as wide as the code ring (her feathers drift a little outside it), turning slowly
			var wd: float = wr * 2.0 * 1.3
			_fx.draw_set_transform(soldier_pos, time_alive * 0.6, Vector2.ONE)
			_fx.draw_texture_rect(wpic[0], Rect2(-wd * 0.5, -wd * 0.5, wd, wd), false, Color(1, 1, 1, 0.9))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for a in _hk_ab:
		var k: float = clampf(1.0 - float(a.t) / maxf(float(a.dur), 0.01), 0.0, 1.0)
		match String(a.kind):
			"junk":   # falling scrap: short streaks coming down on the bugs
				var jpic: Array = _ab_pic("junk_fall")
				for dr in a.drops:
					var dk: float = clampf(float(dr.t) / 0.25, 0.0, 1.0)
					var top: Vector2 = Vector2(dr.pos) + Vector2(18.0, -150.0) * dk
					if not jpic.is_empty():   # her piece, nose first along its fall, the streak behind it where the code streak was
						var jt: Texture2D = jpic[0]
						var jh: float = 62.0
						var jw: float = jh * float(jt.get_width()) / float(jt.get_height())
						_fx.draw_set_transform(top, Vector2(-18.0, 150.0).angle() - PI * 0.5, Vector2.ONE)
						_fx.draw_texture_rect(jt, Rect2(-jw * 0.5, -jh + 10.0, jw, jh), false, Color(1, 1, 1, 0.95))
						_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
						continue
					_fx.draw_line(top + Vector2(6.0, -46.0), top, Color(glow, 0.5), 2.2)
					_fx.draw_set_transform(top, time_alive * 14.0 + float(dr.seed), Vector2.ONE)
					Shots.draw(_fx, "pellet" if int(dr.seed) % 2 == 0 else "boulder", "gizmo", 0.9 if int(dr.seed) % 2 == 0 else 0.6, int(dr.seed), time_alive)
					_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"wall":   # the avalanche: a bright rolling front the width of the sky
				var wy: float = lerpf(BASE_Y - 60.0, -40.0, k)
				var apic: Array = _ab_pic("avalanche_front")
				if not apic.is_empty():   # her rolling band, repeated across the sky: its bright front on the code front, powder down the same 150 px
					var at: Texture2D = apic[int(time_alive * 10.0) % apic.size()]
					var ah: float = 178.0
					var aw: float = ah * float(at.get_width()) / float(at.get_height())
					var ax: float = -fmod(time_alive * 40.0, aw)
					while ax < FIELD_W:
						_fx.draw_texture_rect(at, Rect2(ax, wy - 28.0, aw, ah), false, Color(1, 1, 1, 0.95))
						ax += aw
					continue
				_fx.draw_polygon(PackedVector2Array([Vector2(0, wy), Vector2(FIELD_W, wy), Vector2(FIELD_W, wy + 150.0), Vector2(0, wy + 150.0)]), PackedColorArray([Color(core, 0.75), Color(core, 0.75), Color(glow, 0.0), Color(glow, 0.0)]))
				for i in 13:
					var bx: float = FIELD_W * float(i) / 12.0
					_fx.draw_circle(Vector2(bx, wy + sin(time_alive * 20.0 + i * 1.7) * 6.0), 22.0 + 6.0 * sin(i * 2.3), Color(core, 0.5))
			"ink":    # the cloud: slow blots of ink drifting over the whole sky
				var ia: float = clampf(float(a.t) * 2.0, 0.0, 1.0) * clampf(k * 8.0, 0.0, 1.0)
				var ipic: Array = _ab_pic("ink_cloud")
				for i in 9:
					var ip := Vector2(FIELD_W * (0.1 + 0.1 * i) + sin(time_alive * 0.7 + i * 1.9) * 26.0, BASE_Y * (0.2 + 0.07 * ((i * 5) % 8)) + cos(time_alive * 0.5 + i) * 18.0)
					if not ipic.is_empty():   # her blots, the same nine, as wide as the code blots, slowly turning
						var idd: float = (62.0 + 10.0 * sin(time_alive * 1.3 + i * 0.8)) * 2.2
						_fx.draw_set_transform(ip, time_alive * 0.15 * (1.0 if i % 2 == 0 else -1.0) + i * 0.9, Vector2.ONE)
						_fx.draw_texture_rect(ipic[i % ipic.size()], Rect2(-idd * 0.5, -idd * 0.5, idd, idd), false, Color(1, 1, 1, 0.6 * ia))
						_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
						continue
					_fx.draw_circle(ip, 62.0 + 10.0 * sin(time_alive * 1.3 + i * 0.8), Color(glow, 0.07 * ia))
					_fx.draw_circle(ip, 30.0, Color(glow, 0.06 * ia))
			"roar":   # a shockwave leaving him
				var rpic: Array = _ab_pic("roar_wave")
				if not rpic.is_empty():   # her ring of fire (open at the bottom), as wide as the outer code arc, its CENTRE on him: the circle sits ROAR_MID of the way down her picture (measured: widest bright row y 235-275 of 445)
					var rt: Texture2D = rpic[0]
					var rw: float = (60.0 + 420.0 * k) * 2.0
					var rh: float = rw * float(rt.get_height()) / float(rt.get_width())
					_fx.draw_texture_rect(rt, Rect2(soldier_pos.x - rw * 0.5, soldier_pos.y - rh * ROAR_MID, rw, rh), false, Color(1, 1, 1, (1.0 - k) * 0.9))
					continue
				for i in 3:
					var rr: float = (60.0 + 420.0 * k) * (1.0 - 0.14 * i)
					_fx.draw_arc(soldier_pos, rr, -PI * 0.92, -PI * 0.08, 28, Color(glow.lerp(core, 0.4), (1.0 - k) * (0.8 - 0.2 * i)), 5.0 - 1.2 * i, true)
			"net":    # Storm Net: lightning strung between the enemies it holds, flickering, fading as the hold ends
				var na: float = clampf(float(a.t) * 2.0, 0.0, 1.0)
				var prev: Vector2 = soldier_pos
				var ph: float = floorf(time_alive * 18.0)
				for o in a.net:
					if float(o.hp) <= 0.0:
						continue
					var op: Vector2 = Vector2(o.pos)
					var mid: Vector2 = prev.lerp(op, 0.5) + (op - prev).orthogonal().normalized() * sin(ph + float(o.id)) * 9.0
					_fx.draw_polyline(PackedVector2Array([prev, mid, op]), Color(glow, 0.45 * na), 3.0)
					_fx.draw_polyline(PackedVector2Array([prev, mid, op]), Color(core, 0.8 * na), 1.2)
					prev = op
			"bombs":  # Carpet Bomb: each bomb arcs in from above him onto its spot, its spot marked by a ring
				for dr in a.drops:
					if dr.done:
						continue
					var bk: float = clampf(1.0 - float(dr.t) / float(dr.t0), 0.0, 1.0)
					var from_p: Vector2 = soldier_pos + Vector2(0.0, -30.0)
					var bp: Vector2 = from_p.lerp(Vector2(dr.pos), bk)
					_fx.draw_arc(Vector2(dr.pos), 70.0 * (1.1 - 0.3 * bk), 0.0, TAU, 22, Color(glow, 0.12 + 0.3 * bk), 1.4, true)
					_fx.draw_set_transform(bp, (Vector2(dr.pos) - from_p).angle(), Vector2.ONE)
					Shots.draw(_fx, "boulder", "cinder", 1.0 + LOB_ARC * sin(bk * PI), int(dr.t0 * 100.0), time_alive)
					_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"barge":  # Tusk Charge: a band of ice racing up his lane, a bright front with two tusks of light
				var fy: float = lerpf(float(a.y0) - 30.0, -40.0, k)
				var hx: float = float(a.half)
				var ax: float = float(a.x)
				var fade: float = 1.0 - k * 0.6
				_fx.draw_polygon(PackedVector2Array([Vector2(ax - hx, fy), Vector2(ax + hx, fy), Vector2(ax + hx, float(a.y0)), Vector2(ax - hx, float(a.y0))]),
					PackedColorArray([Color(core, 0.45 * fade), Color(core, 0.45 * fade), Color(glow, 0.0), Color(glow, 0.0)]))
				_fx.draw_line(Vector2(ax - hx, fy), Vector2(ax + hx, fy), Color(core, 0.9 * fade), 3.0)
				for s in [-1.0, 1.0]:
					var tb := Vector2(ax + s * hx * 0.35, fy)
					_fx.draw_colored_polygon(PackedVector2Array([tb + Vector2(-6.0, 14.0), tb + Vector2(s * 4.0, -26.0), tb + Vector2(6.0, 14.0)]), Color(core, 0.85 * fade))

# a Mirror Image phantom / the Echo decoy as Luna's foxfire figure (her two flicker frames), over the stand-in
# shape's place (56 px tall, its middle a little above the point); false = not painted yet, draw the shape
func _hk_phantom_pic(at: Vector2, a: float, nth: int) -> bool:
	var fr: Array = _ab_pic("mirage_phantom")
	if fr.is_empty():
		return false
	var t: Texture2D = fr[(int(time_alive * 12.0) + nth) % fr.size()]
	var h: float = 56.0
	var w: float = h * float(t.get_width()) / float(t.get_height())
	_fx.draw_texture_rect(t, Rect2(at.x - w * 0.5, at.y - 6.0 - h * 0.5, w, h), false, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
	return true

# THE SPECIALTY WEAPONS of the second six (Arsenal.SPECIALS; kinds "hk_*" in _sp_objs)
func _hk_sp_fire(crowd: Dictionary, from0: Vector2) -> void:
	match _sp_id:
		# WAVE 1 (2026-12-05)
		"cinder":   # Mortar Nest: five bombs onto the thickest crowd, one after another
			var drops: Array = []
			for i in 5:
				var t0: float = 0.5 + 0.22 * float(i)
				drops.append({"pos": Vector2(crowd.pos) + Vector2(rng.randf_range(-36.0, 36.0), rng.randf_range(-30.0, 30.0)), "t": t0, "t0": t0, "done": false})
			_sp_objs.append({"kind": "hk_mortar", "pos": Vector2(crowd.pos), "t": 1.7, "dur": 1.7, "drops": drops})
			Sfx.play("shot_ball", 0.75)
		"tusk":     # Ice Floe: a slab of ice slides up his lane, shoving and chilling
			_sp_objs.append({"kind": "hk_floe", "pos": Vector2(soldier_pos.x, soldier_pos.y - 34.0), "t": 1.4, "dur": 1.4, "hits": {}})
			Sfx.play("shield", 1.2)
		"prism":    # Crystal Shard: a crystal beside him splits its light onto the three nearest enemies
			_sp_objs.append({"kind": "hk_crystal", "pos": Vector2(soldier_pos), "t": 6.0, "dur": 6.0, "tick": 0.2, "flash": 0.0, "to": []})
			Sfx.play("shot_charge", 1.4)
		# WAVE 1, B
		"arc":      # Storm Pylon (was Tesla Coil): a pylon beside him zaps the two nearest enemies, and each zap jumps on once
			_sp_objs.append({"kind": "hk_coil", "pos": Vector2(soldier_pos), "t": 6.0, "dur": 6.0, "tick": 0.2})
			Sfx.play("shot_charge", 1.2)
		"solstice": # Star Seed: a small star planted in the thickest crowd pulses lightning five times
			_sp_objs.append({"kind": "hk_seed", "pos": Vector2(crowd.pos), "t": 2.4, "dur": 2.4, "tick": 0.3, "n": 5, "flash": 0.0})
			Sfx.play("shot_ball", 1.3)
		"berg":     # Frost Bloom: ice spikes burst round him three times, freezing what they catch
			_sp_objs.append({"kind": "hk_bloom", "pos": Vector2(soldier_pos), "t": 1.2, "dur": 1.2, "tick": 0.0, "n": 3, "flash": 0.0})
			Sfx.play("shield", 1.1)
		"orbit":    # Satellite: a small moon circles him and fires at the nearest bug
			_sp_objs.append({"kind": "hk_sat", "pos": Vector2(soldier_pos), "t": 7.0, "dur": 7.0, "tick": 0.3, "flash": 0.0, "to": Vector2.ZERO})
			Sfx.play("shot_charge", 1.3)
		"gizmo":    # Magnet Mine: pulls bugs together, then blows
			_sp_objs.append({"kind": "hk_mine", "pos": Vector2(crowd.pos), "from": from0, "t": 1.7, "dur": 1.7})
			Sfx.play("shot_ball", 0.7)
		"tundra":   # Ice Wall: a wall in front of the base that stops enemy shots
			_sp_objs.append({"kind": "hk_wall", "pos": Vector2(FIELD_W * 0.5, BASE_Y - DOME_RY - 48.0), "t": 5.0, "dur": 5.0})
			Sfx.play("shield", 0.9)
		"inkwell":  # Tentacle: grabs the toughest bug that is not a boss and holds it
			var tough = null
			for e in enemies:
				if _can_hurt(e) and float(e.hp) > 0.0 and String(e.type) != "crate" and (tough == null or (_is_boss(tough) and not _is_boss(e)) or (_is_boss(tough) == _is_boss(e) and float(e.hp) > float(tough.hp))):
					tough = e
			if tough == null:
				_sp_t = 0.5
				return
			_sp_objs.append({"kind": "hk_tent", "pos": Vector2(tough.pos), "id": int(tough.id), "t": 3.0, "dur": 3.0, "tick": 0.0})
			Sfx.play("shot_ball", 0.6)
		"mirage":   # Fox Ring: a ring of foxfire circles him
			_sp_objs.append({"kind": "hk_ring", "pos": Vector2(soldier_pos), "t": 5.0, "dur": 5.0, "tick": 0.0})
			Sfx.play("stream", 1.2, 6.0)
		"blaze":    # Solar Flare: a burst of light round him (it waits for a bug to be near)
			var close := false
			for e in enemies:
				close = close or (_can_hurt(e) and Vector2(e.pos).distance_to(soldier_pos) < 205.0 + float(e.r) * 0.5)
			if not close:
				_sp_t = 0.4
				return
			for e in enemies:
				if Vector2(e.pos).distance_to(soldier_pos) < 205.0 + float(e.r) * 0.5:
					_sp_hit(e, 7.0)
					if e.type != "spore":
						_ignite(e, 2.0, (0.004 if _is_boss(e) else 0.03) * float(e.hp_max))
			_sp_objs.append({"kind": "hk_flare", "pos": Vector2(soldier_pos), "t": 0.45, "dur": 0.45})
			Sfx.play("boom", 1.3)
			shake = maxf(shake, 0.25)

func _hk_sp_update(o: Dictionary, delta: float, _born: Array) -> void:
	match String(o.kind):
		"hk_coil":     # Arc's Storm Pylon
			o.pos = soldier_pos + Vector2(48.0, -26.0 + sin(time_alive * 3.0) * 4.0)
			o.tick = float(o.tick) - delta
			if float(o.tick) <= 0.0:
				o.tick = 0.5
				var pool: Array = enemies.filter(func(x): return _can_hurt(x) and float(x.hp) > 0.0 and String(x.type) != "crate" and float(x.pos.y) > 30.0 and Vector2(x.pos).distance_to(o.pos) < 340.0)
				pool.sort_custom(func(a, b): return Vector2(a.pos).distance_squared_to(o.pos) < Vector2(b.pos).distance_squared_to(o.pos))
				for i in mini(2, pool.size()):
					var t1: Dictionary = pool[i]
					_sp_hit(t1, 1.0)
					zaps.append({"a": Vector2(o.pos), "b": Vector2(t1.pos), "life": 0.16, "seed": rng.randf() * 100.0, "col": Shots.colours(_shot_key)[1]})
					var t2 = null
					var bd: float = 150.0 * 150.0
					for x in enemies:
						if x != t1 and _can_hurt(x) and float(x.hp) > 0.0 and String(x.type) != "crate" and Vector2(x.pos).distance_squared_to(t1.pos) < bd:
							bd = Vector2(x.pos).distance_squared_to(t1.pos)
							t2 = x
					if t2 != null:
						_sp_hit(t2, 0.5)
						zaps.append({"a": Vector2(t1.pos), "b": Vector2(t2.pos), "life": 0.16, "seed": rng.randf() * 100.0, "col": Shots.colours(_shot_key)[1]})
				if not pool.is_empty():
					Sfx.play("shot_pellet", 1.5)
		"hk_seed":     # Solstice's Star Seed: five pulses of lightning round it
			o.flash = maxf(float(o.flash) - delta, 0.0)
			o.tick = float(o.tick) - delta
			if float(o.tick) <= 0.0 and int(o.n) > 0:
				o.tick = 0.4
				o.n = int(o.n) - 1
				o.flash = 0.2
				for e in enemies:
					if _can_hurt(e) and String(e.type) != "crate" and Vector2(e.pos).distance_to(o.pos) < 72.0 + float(e.r) * 0.5:
						_sp_hit(e, 1.2)
						e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.0)
						e.slow = maxf(float(e.get("slow", 0.0)), 0.3)
				Sfx.play("shot_pellet", 1.7)
		"hk_bloom":    # Berg's Frost Bloom: three bursts of ice spikes round him
			o.pos = Vector2(soldier_pos)
			o.flash = maxf(float(o.flash) - delta, 0.0)
			o.tick = float(o.tick) - delta
			if float(o.tick) <= 0.0 and int(o.n) > 0:
				o.tick = 0.35
				o.n = int(o.n) - 1
				o.flash = 0.3
				for e in enemies:
					if not _can_hurt(e) or String(e.type) == "crate" or Vector2(e.pos).distance_to(o.pos) > 140.0 + float(e.r) * 0.5:
						continue
					_sp_hit(e, 1.6)
					if _is_boss(e):
						e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.5)
						e.slow = maxf(float(e.get("slow", 0.0)), 0.35)
					else:
						e.freeze_t = maxf(float(e.get("freeze_t", 0.0)), 0.8)
				Sfx.play("hit", 0.7)
		"hk_mortar":   # Cinder's Mortar Nest: each bomb lands and bursts
			for dr in o.drops:
				if dr.done:
					continue
				dr.t = float(dr.t) - delta
				if float(dr.t) > 0.0:
					continue
				dr.done = true
				for e in enemies:
					if Vector2(e.pos).distance_to(dr.pos) < 64.0 + float(e.r) * 0.5 and String(e.type) != "crate":
						_sp_hit(e, 2.2)
						if e.type != "spore":
							_ignite(e, 1.5, (0.003 if _is_boss(e) else 0.025) * float(e.hp_max))
				_fx_add("nova", Vector2(dr.pos), 64.0, 0.3, 0.0, 1.8, Shots.colours(_shot_key)[1])
				Sfx.play("boom", rng.randf_range(1.1, 1.3))
		"hk_floe":     # Tusk's Ice Floe: up his lane, shoving and chilling what it meets
			o.pos = Vector2(o.pos) + Vector2(0.0, -560.0 * delta)
			for e in enemies:
				if o.hits.has(e.id) or not _can_hurt(e) or String(e.type) == "crate":
					continue
				if absf(float(e.pos.x) - float(o.pos.x)) > 48.0 + float(e.r) * 0.5 or absf(float(e.pos.y) - float(o.pos.y)) > 26.0 + float(e.r) * 0.5:
					continue
				o.hits[e.id] = true
				_sp_hit(e, 3.0)
				if not _is_boss(e):
					e.pos = Vector2(e.pos) + Vector2(0.0, -minf(60.0, maxf(float(e.pos.y) - 30.0, 0.0)))
				e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.5)
				e.slow = maxf(float(e.get("slow", 0.0)), 0.35)
			if float(o.pos.y) < -40.0:
				o.t = 0.0
		"hk_crystal":  # Prism's Crystal Shard: it hovers beside him and splits its light onto three enemies
			o.pos = soldier_pos + Vector2(-46.0, -22.0 + sin(time_alive * 3.0) * 5.0)
			o.flash = maxf(float(o.flash) - delta, 0.0)
			o.tick = float(o.tick) - delta
			if float(o.tick) <= 0.0:
				o.tick = 0.5
				var pool: Array = enemies.filter(func(x): return _can_hurt(x) and float(x.hp) > 0.0 and String(x.type) != "crate" and float(x.pos.y) > 30.0)
				pool.sort_custom(func(a, b): return Vector2(a.pos).distance_squared_to(o.pos) < Vector2(b.pos).distance_squared_to(o.pos))
				var to: Array = []
				for i in mini(3, pool.size()):
					_sp_hit(pool[i], 0.8)
					if not _is_boss(pool[i]):
						pool[i]["blind_until"] = maxf(float(pool[i].get("blind_until", 0.0)), time_alive + DAZZLE_T)
					to.append(Vector2(pool[i].pos))
				o.to = to
				if not to.is_empty():
					o.flash = 0.14
					Sfx.play("shot_pellet", 1.6)
		"hk_sat":
			var ang: float = time_alive * 2.4
			o.pos = soldier_pos + Vector2(cos(ang), sin(ang) * 0.55) * 50.0 + Vector2(0.0, -8.0)
			o.flash = maxf(float(o.flash) - delta, 0.0)
			o.tick = float(o.tick) - delta
			if float(o.tick) <= 0.0:
				o.tick = 0.45
				var near = null
				for e in enemies:
					if _can_hurt(e) and float(e.hp) > 0.0 and float(e.pos.y) > 30.0 and (near == null or Vector2(e.pos).distance_squared_to(o.pos) < Vector2(near.pos).distance_squared_to(o.pos)):
						near = e
				if near != null:
					_sp_hit(near, 1.3)
					o.flash = 0.12
					o.to = Vector2(near.pos)
					_fx_add("impact", near.pos, 22.0, 0.2, rng.randf() * TAU, 1.6, Shots.colours(_shot_key)[1])
					Sfx.play("shot_pellet", 1.5)
		"hk_mine":
			for e in enemies:
				var d: float = Vector2(e.pos).distance_to(o.pos)
				if not _is_boss(e) and _can_hurt(e) and d < 130.0 and String(e.type) != "crate":
					e.pos = Vector2(e.pos) + (Vector2(o.pos) - Vector2(e.pos)).limit_length(90.0 * delta)
			if float(o.t) <= 0.0:
				for e in enemies:
					if Vector2(e.pos).distance_to(o.pos) < 88.0 + float(e.r) * 0.5:
						_sp_hit(e, 6.0)
				_fx_add("nova", o.pos, 80.0, 0.4, 0.0, 1.8, Shots.colours(_shot_key)[1])
				Sfx.play("boom", 1.0)
				shake = maxf(shake, 0.25)
		"hk_wall":
			var wy: float = float(o.pos.y)
			var kept: Array = []
			for eb in enemy_bullets:
				if absf(float(eb.pos.y) - wy) < 12.0 and float(eb.vel.y) > 0.0 and (not eb.get("boss", false) or eb.get("base", false)):
					_burst_gone(eb)   # ENEMY STYLES: a rivet of a burst stopped = the whole burst
					sparks.append({"pos": Vector2(eb.pos), "vel": Vector2(rng.randf_range(-60, 60), rng.randf_range(-80, -20)), "life": 0.3, "col": Color(0.8, 0.93, 1.0)})
					continue
				kept.append(eb)
			enemy_bullets = kept
			for e in enemies:   # a bug that pushes through the wall comes out cold
				if absf(float(e.pos.y) - wy) < 16.0:
					e.slow_t = maxf(float(e.get("slow_t", 0.0)), 1.0)
					e.slow = maxf(float(e.get("slow", 0.0)), 0.3)
		"hk_tent":
			var held = null
			for e in enemies:
				if int(e.id) == int(o.id) and float(e.hp) > 0.0:
					held = e
			if held == null:
				o.t = 0.0
				return
			o.pos = Vector2(held.pos)
			o["r"] = float(held.r)   # (the tentacle picture is sized to the bug it holds)
			if not _is_boss(held):
				held.freeze_t = maxf(float(held.get("freeze_t", 0.0)), 0.12)
			o.tick = float(o.tick) - delta
			if float(o.tick) <= 0.0:
				o.tick = 0.5
				_sp_hit(held, 1.3)
		"hk_ring":
			o.pos = Vector2(soldier_pos)
			o.tick = float(o.tick) - delta
			if float(o.tick) <= 0.0:
				o.tick = 0.3
				for e in enemies:
					if Vector2(e.pos).distance_to(o.pos) < 132.0 + float(e.r) * 0.5:
						_sp_hit(e, 0.9)
						_hk_ghost(e, _hero_unit() * 0.8, 1.0, false)

# Luna's OBJECT pictures of the second six (the moon, the magnet mine, the ice wall, the ink tentacle):
# solid things, so they are drawn with the bugs (_draw_special_solid), not on the light layer.
# Sizes follow the shapes they replace; nothing here changes what the weapon does.
const HK_WALL_N := 3   # her wall (seen from the front, tallest in the middle) is set side by side this many times across the sky
func _hk_sp_solid(o: Dictionary, over: bool = false) -> void:
	var p: Vector2 = o.pos
	var k: float = clampf(1.0 - float(o.t) / maxf(float(o.get("dur", 1.0)), 0.01), 0.0, 1.0)
	match String(o.kind):
		"hk_sat":
			if _fx_tex.has("spec_moon"):
				var s: float = 34.0 * clampf(k * 12.0, 0.0, 1.0)
				draw_texture_rect(_fx_tex["spec_moon"], Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, clampf(float(o.t) * 3.0, 0.0, 1.0)))
		"hk_mine":
			if over and _fx_tex.has("spec_mine"):
				var at: Vector2 = Vector2(o.from).lerp(p, clampf(k * 5.0, 0.0, 1.0))
				var s: float = 46.0 * (0.6 + 0.4 * clampf(k * 5.0, 0.0, 1.0))
				draw_set_transform(at, time_alive * 1.2, Vector2.ONE)
				draw_texture_rect(_fx_tex["spec_mine"], Rect2(Vector2(-s, -s) * 0.5, Vector2(s, s)), false, Color(1.5, 1.45, 1.4))   # lifted like the coil: rust is dark on the night sky
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"hk_wall":
			if _fx_tex.has("spec_icewall"):
				var tex: Texture2D = _fx_tex["spec_icewall"]
				var wa: float = clampf(k * 8.0, 0.0, 1.0) * clampf(float(o.t) * 2.0, 0.0, 1.0)
				var ww: float = FIELD_W / float(HK_WALL_N) * 1.12   # a little overlap: her ends taper to small blocks
				var wh: float = ww * tex.get_height() / float(tex.get_width())
				var rise: float = 0.35 + 0.65 * clampf(k * 8.0, 0.0, 1.0)   # it grows out of the line it stands on
				for i in HK_WALL_N:
					var cx: float = FIELD_W * (float(i) + 0.5) / float(HK_WALL_N)
					draw_texture_rect(tex, Rect2(cx - ww * 0.5, p.y + 14.0 - wh * rise, ww, wh * rise), false, Color(1, 1, 1, 0.92 * wa))
		"hk_tent":
			if over and _fx_tex.has("spec_tentacle"):
				var grow: float = clampf(k * 10.0, 0.0, 1.0)
				var s: float = clampf(float(o.get("r", 18.0)) * 3.4, 60.0, 190.0) * (0.6 + 0.4 * grow)
				draw_set_transform(p, sin(time_alive * 2.2) * 0.25, Vector2.ONE)   # it shifts its grip a little
				draw_texture_rect(_fx_tex["spec_tentacle"], Rect2(Vector2(-s, -s) * 0.5, Vector2(s, s)), false, Color(1.5, 1.4, 1.6, grow * clampf(float(o.t) * 4.0, 0.0, 1.0)))   # lifted: black ink on a night sky
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _hk_sp_draw(o: Dictionary, k: float, core: Color, glow: Color) -> void:
	var p: Vector2 = o.pos
	match String(o.kind):
		# WAVE 1, B stand-ins (light only), until Luna paints them
		"hk_coil":     # a small coil: two bright rings on a post, a spark at the top
			var ca: float = clampf(k * 8.0, 0.0, 1.0) * clampf(float(o.t) * 2.0, 0.0, 1.0)
			_fx.draw_line(p + Vector2(0, 10), p + Vector2(0, -10), Color(glow, 0.6 * ca), 3.0)
			for i in 3:
				_fx.draw_arc(p + Vector2(0, 6.0 - 6.0 * i), 7.0 - float(i), 0.0, TAU, 12, Color(core, 0.75 * ca), 1.4, true)
			_fx.draw_circle(p + Vector2(0, -13), 3.0 + sin(time_alive * 30.0), Color(core, ca))
		"hk_seed":     # a turning four-point star, a ring at each pulse
			var sa: float = clampf(k * 8.0, 0.0, 1.0) * clampf(float(o.t) * 3.0, 0.0, 1.0)
			_fx.draw_circle(p, 14.0, Color(glow, 0.18 * sa))
			_fx.draw_set_transform(p, time_alive * 2.5, Vector2.ONE)
			_fx.draw_colored_polygon(PackedVector2Array([Vector2(0, -12), Vector2(3, -3), Vector2(12, 0), Vector2(3, 3), Vector2(0, 12), Vector2(-3, 3), Vector2(-12, 0), Vector2(-3, -3)]), Color(core, 0.9 * sa))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if float(o.flash) > 0.0:
				_fx.draw_arc(p, 72.0 * (1.2 - float(o.flash) * 2.0), 0.0, TAU, 28, Color(glow, float(o.flash) * 3.0), 2.0, true)
		"hk_bloom":    # a ring of ice spikes thrust out round him at each burst
			if float(o.flash) > 0.0:
				var bk: float = 1.0 - float(o.flash) / 0.3
				for i in 12:
					var sd: Vector2 = Vector2.RIGHT.rotated(TAU * float(i) / 12.0 + float(o.n) * 0.26)
					var base_p: Vector2 = p + sd * (40.0 + 60.0 * bk)
					_fx.draw_colored_polygon(PackedVector2Array([base_p - sd.orthogonal() * 6.0, base_p + sd * (26.0 + 14.0 * bk), base_p + sd.orthogonal() * 6.0]), Color(core, 0.85 * (1.0 - bk * 0.6)))
				_fx.draw_arc(p, 140.0 * (0.4 + 0.6 * bk), 0.0, TAU, 32, Color(glow, 0.5 * (1.0 - bk)), 2.0, true)
		"hk_mortar":   # bombs arcing in from him onto the crowd, each spot ringed
			for dr in o.drops:
				if dr.done:
					continue
				var bk: float = clampf(1.0 - float(dr.t) / float(dr.t0), 0.0, 1.0)
				var from_p: Vector2 = soldier_pos + Vector2(0.0, -30.0)
				_fx.draw_arc(Vector2(dr.pos), 64.0 * (1.1 - 0.3 * bk), 0.0, TAU, 20, Color(glow, 0.1 + 0.3 * bk), 1.3, true)
				_fx.draw_set_transform(from_p.lerp(Vector2(dr.pos), bk), (Vector2(dr.pos) - from_p).angle(), Vector2.ONE)
				Shots.draw(_fx, "boulder", _shot_key, 0.8 + LOB_ARC * sin(bk * PI), int(float(dr.t0) * 100.0), time_alive)
				_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"hk_floe":     # a slab of ice sliding up the lane
			var fa: float = clampf(float(o.t) * 3.0, 0.0, 1.0)
			_fx.draw_rect(Rect2(p.x - 48.0, p.y - 18.0, 96.0, 36.0), Color(glow, 0.3 * fa))
			_fx.draw_rect(Rect2(p.x - 44.0, p.y - 14.0, 88.0, 10.0), Color(core, 0.6 * fa))
			_fx.draw_line(Vector2(p.x - 48.0, p.y - 18.0), Vector2(p.x + 48.0, p.y - 18.0), Color(core, 0.9 * fa), 2.0)
			for i in 4:
				_fx.draw_circle(Vector2(p.x - 36.0 + 24.0 * i, p.y + 26.0 + 6.0 * sin(time_alive * 9.0 + i)), 3.0, Color(core, 0.5 * fa))
		"hk_crystal":  # a turning crystal, and the three rays of its last split
			var ca: float = clampf(k * 8.0, 0.0, 1.0) * clampf(float(o.t) * 2.0, 0.0, 1.0)
			_fx.draw_circle(p, 16.0, Color(glow, 0.16 * ca))
			_fx.draw_set_transform(p, time_alive * 1.6, Vector2.ONE)
			_fx.draw_colored_polygon(PackedVector2Array([Vector2(0, -13), Vector2(7, 0), Vector2(0, 13), Vector2(-7, 0)]), Color(glow.lerp(core, 0.5), 0.9 * ca))
			_fx.draw_colored_polygon(PackedVector2Array([Vector2(0, -8), Vector2(3, 0), Vector2(0, 8), Vector2(-3, 0)]), Color(core, ca))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if float(o.flash) > 0.0:
				var ri := 0
				for to in o.to:
					_fx.draw_line(p, Vector2(to), Color(Color.from_hsv(fposmod(0.33 * ri + time_alive * 0.3, 1.0), 0.45, 1.0), float(o.flash) / 0.14), 1.8, true)
					ri += 1
		"hk_sat":   # a small moon, and the line of its shot
			var fade: float = clampf(float(o.t) * 3.0, 0.0, 1.0)
			if not _fx_tex.has("spec_moon"):   # (Luna's moon is drawn solid, _hk_sp_solid; here only the line of its shot)
				_fx.draw_circle(p, 13.0, Color(glow, 0.2 * fade))
				_fx.draw_circle(p, 7.5, Color(glow.lerp(core, 0.5), 0.95 * fade))
				_fx.draw_circle(p + Vector2(2.2, -1.6), 5.0, Color(core, fade))
			if float(o.flash) > 0.0:
				_fx.draw_line(p, o.to, Color(core, float(o.flash) / 0.12), 1.8, true)
		"hk_mine":  # a spiked mine, its pull marked, blinking faster as it runs down
			var at: Vector2 = Vector2(o.from).lerp(p, clampf(k * 5.0, 0.0, 1.0))
			var bl: float = 0.5 + 0.5 * sin(time_alive * (10.0 + 30.0 * k))
			if _fx_tex.has("spec_mine"):   # Luna's mine (solid) and her pull: the spiral turns, and faster as the mine runs down
				_sp_pic("mine_pull", p, 290.0, -time_alive * (1.6 + 2.4 * k), 0.85 * clampf(k * 5.0, 0.0, 1.0))
				_fx.draw_circle(at, 4.0, Color(core, 0.8 * bl))
				return
			_fx.draw_arc(p, 130.0, 0.0, TAU, 44, Color(glow, 0.2), 1.2, true)
			_fx.draw_set_transform(at, 0.0, Vector2.ONE)
			_fx.draw_colored_polygon(Shots._ngon(16, 15.0, time_alive * 2.0, 9.0), Color(glow.lerp(core, 0.2), 0.9))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_fx.draw_circle(at, 5.0, Color(core, bl))
			for i in 4:
				var ma: float = time_alive * 3.0 + i * 1.5708
				_fx.draw_arc(p, 130.0 * (1.0 - fposmod(time_alive * 0.9 + i * 0.25, 1.0)), ma, ma + 0.9, 8, Color(glow, 0.35), 1.4, true)
		"hk_wall":  # a wall of ice blocks across the sky in front of the base
			var wa: float = clampf(k * 8.0, 0.0, 1.0) * clampf(float(o.t) * 2.0, 0.0, 1.0)
			if _fx_tex.has("spec_icewall"):   # Luna's wall is drawn solid; here only the cold light along its foot
				_fx.draw_rect(Rect2(0.0, p.y - 2.0, FIELD_W, 16.0), Color(glow, 0.16 * wa))
				return
			_fx.draw_rect(Rect2(0.0, p.y - 9.0, FIELD_W, 18.0), Color(glow, 0.22 * wa))
			var nblk: int = 12
			for i in nblk:
				var bx: float = FIELD_W * (float(i) + 0.5) / float(nblk)
				_fx.draw_set_transform(Vector2(bx, p.y), 0.0, Vector2.ONE)
				_fx.draw_colored_polygon(Shots._ngon(6, 15.0 + 2.0 * sin(i * 2.1), PI / 6.0 + sin(i * 1.3) * 0.2), Color(glow.lerp(core, 0.45), 0.6 * wa))
				_fx.draw_colored_polygon(PackedVector2Array([Vector2(-3, -24), Vector2(0, -12), Vector2(3, -24), Vector2(0, -34.0 - 4.0 * sin(i * 1.9))]), Color(core, 0.7 * wa))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_fx.draw_line(Vector2(0.0, p.y - 9.0), Vector2(FIELD_W, p.y - 9.0), Color(core, 0.6 * wa), 1.5)
		"hk_tent":  # a tentacle curling up from him to the bug, wrapped round it
			var from: Vector2 = soldier_pos + Vector2(0.0, -10.0)
			var pts := PackedVector2Array()
			var grow: float = clampf(k * 10.0, 0.0, 1.0)
			for i in 15:
				var f: float = float(i) / 14.0 * grow
				var q: Vector2 = from.lerp(p, f)
				pts.append(q + (p - from).orthogonal().normalized() * sin(f * 9.0 + time_alive * 6.0) * 12.0 * (1.0 - f))
			_fx.draw_polyline(pts, Color(glow, 0.55), 7.0, true)
			_fx.draw_polyline(pts, Color(core, 0.8), 2.0, true)
			for i in range(2, 15, 3):
				_fx.draw_circle(pts[i], 2.6, Color(core, 0.9))
			if not _fx_tex.has("spec_tentacle"):   # (Luna's coiled tentacle is drawn solid round the bug, _hk_sp_solid)
				_fx.draw_arc(p, 20.0, time_alive * 5.0, time_alive * 5.0 + PI * 1.6, 18, Color(glow.lerp(core, 0.3), 0.9 * grow), 4.0, true)
		"hk_ring":  # a ring of foxfire: tongues of flame circling him
			var ra: float = clampf(k * 8.0, 0.0, 1.0) * clampf(float(o.t) * 2.0, 0.0, 1.0)
			_fx.draw_arc(p, 126.0, 0.0, TAU, 48, Color(glow, 0.3 * ra), 2.0, true)
			if _fx_tex.has("spec_foxfire"):   # Luna's flame, six of them, heads leading round the ring
				for i in 6:
					var fa: float = time_alive * 3.2 + TAU * i / 6.0
					_sp_pic("foxfire", p + Vector2(cos(fa), sin(fa)) * 126.0, 58.0 + 5.0 * sin(time_alive * 9.0 + i * 1.7), fa + PI, ra)
				return
			for i in 10:
				var a0: float = time_alive * 3.2 + TAU * i / 10.0
				var c0: Vector2 = p + Vector2(cos(a0), sin(a0)) * 126.0
				var out: Vector2 = Vector2(cos(a0), sin(a0))
				_fx.draw_colored_polygon(PackedVector2Array([c0 - out.orthogonal() * 6.0, c0 + out * (15.0 + 5.0 * sin(time_alive * 17.0 + i)), c0 + out.orthogonal() * 6.0]), Color(glow, 0.7 * ra))
				_fx.draw_colored_polygon(PackedVector2Array([c0 - out * 4.0, c0 + out * 4.0, c0 - out.orthogonal() * 17.0]), Color(glow, 0.45 * ra))
				_fx.draw_circle(c0, 3.5, Color(core, ra))
		"hk_flare": # a burst of light round him
			if _sp_pic("flare", p, 470.0 * (0.4 + 0.6 * k), time_alive * 0.6, minf(1.0, 2.2 * (1.0 - k))):   # Luna's ring of fire, grown from small to its reach (205 px; the ring fills 90% of her picture)
				_fx.draw_circle(p, 110.0 * (0.4 + 0.6 * k), Color(core, 0.25 * (1.0 - k)))
				return
			_fx.draw_circle(p, 205.0 * (0.4 + 0.6 * k), Color(glow, 0.3 * (1.0 - k)))
			_fx.draw_circle(p, 110.0 * (0.4 + 0.6 * k), Color(core, 0.35 * (1.0 - k)))
			_fx.draw_set_transform(p, 0.0, Vector2.ONE)
			_fx.draw_colored_polygon(Shots._ngon(24, 190.0 * (0.4 + 0.6 * k), time_alive, 120.0 * (0.4 + 0.6 * k)), Color(glow, 0.25 * (1.0 - k)))
			_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_fx.draw_arc(p, 205.0 * (0.4 + 0.6 * k), 0.0, TAU, 48, Color(core, 0.8 * (1.0 - k)), 2.5, true)

# ------------------------------------------------------------------ RESUME AFTER A CRASH
# (Rudy 2026-11-30: "if the game crashes while you are in a match, when you load back up it asks:
# continue where you left off?") A campaign fight (Standard or Elite; not a trial, Horde, an Expedition
# or a borrowed-kit week) notes where it stands at the START of every wave after the first: save
# "resume" {stage, elite, wave, cards, level, xp, picks, refreshes, hp, shield, hull (shares), score,
# kills, coins, hero}. The note is wiped when the fight ends or the player leaves. If the game dies in
# between, Home finds it and asks (hub.gd _resume_ask): yes = save "resume_go" and back into the fight at
# the start of that wave with the cards, levels and damage as they were; no = the note is wiped.
var _resume := {}

func _resume_ok() -> bool:
	return not _preview and not _is_trial() and not horde and not run_mode and not _kit_on

func _checkpoint() -> void:
	if not _resume_ok() or wave_index < 1 or stage_cleared or game_over:
		return
	_write_save({"resume": {"stage": stage, "elite": elite, "wave": wave_index, "cards": card_levels.duplicate(true),
		"level": run_level, "xp": run_xp, "picks": _hero_picks, "refreshes": refreshes,
		"hp": pilot_hp / maxf(pilot_hp_max, 1.0), "shield": shield / maxf(shield_max, 1.0), "hull": hull / maxf(hull_max, 1.0),
		"score": score, "kills": kills, "coins": _coins_f, "hero": _hero_id, "hq": _hq_n, "wind": _wind_used,
		# (night round 2: these came back as zero, so a hurt hero still earned "Take no damage" and the parts picked
		# up before the crash were lost)
		"hp_lost": _hp_lost, "hurt": _took_damage, "parts": _parts_got.duplicate(), "gems": _gems_got,
		"kills_by": _kills_by.duplicate(), "abilities": _abilities_used, "heat": heat}})   # (heat: a resume keeps the Heat it was fought at)

func _resume_clear() -> void:
	if _preview:
		return
	var d := _read_save()
	var r = d.get("resume", {})
	if typeof(r) == TYPE_DICTIONARY and r.is_empty() and not bool(d.get("resume_go", false)):
		return
	_write_save({"resume": {}, "resume_go": false})

# after the stage is set up: put the interrupted fight back (the same way an Expedition fight puts its cards back)
func _resume_begin() -> void:
	var rs: Dictionary = _resume
	_resume = {}
	var cards = rs.get("cards", {})
	if typeof(cards) == TYPE_DICTIONARY:
		_replaying = true
		for id in cards:
			for i in maxi(int(cards[id]) - int(card_levels.get(id, 0)), 0):   # only the levels it lacks: the ASCEND hero card is already in hand at 1 (_start_hero_card), and the note counts that level too
				if Cards.CARDS.has(id) or Cards.FUSIONS.has(id) or Cards.BONDS.has(id):
					_pick_card(String(id))
		_replaying = false
	_wind_used = bool(rs.get("wind", false))   # Second Wind spent before the crash stays spent
	if _wind_used:
		_second_wind = 0
	picking = false
	if _card_panel:
		_card_panel.visible = false
	_hero_picks = int(rs.get("picks", 0))
	_evo_due = 0
	run_level = maxi(int(rs.get("level", 1)), 1)
	run_xp = maxf(float(rs.get("xp", 0.0)), 0.0)
	refreshes = maxi(int(rs.get("refreshes", refreshes)), 0)
	pilot_hp = clampf(float(rs.get("hp", 1.0)), 0.05, 1.0) * pilot_hp_max
	shield = clampf(float(rs.get("shield", 1.0)), 0.0, 1.0) * shield_max
	hull = clampf(float(rs.get("hull", 1.0)), 0.05, 1.0) * hull_max
	score = maxi(int(rs.get("score", 0)), 0)
	kills = maxi(int(rs.get("kills", 0)), 0)
	_hq_n = maxi(int(rs.get("hq", 0)), 0)   # HERO QUESTS: his own kind up to the note (counted once, at the end)
	_coins_f = maxf(float(rs.get("coins", 0.0)), 0.0)
	coins_earned = int(_coins_f)   # (the coin tile and the pay read this one: a fight ended before the next coin paid +0)
	_hp_lost = maxf(float(rs.get("hp_lost", 0.0)), 0.0)
	if _hp_lost <= 0.0 and float(rs.get("hp", 1.0)) < 0.999:   # a note from before these were kept: hurt is hurt
		_hp_lost = (1.0 - float(rs.get("hp", 1.0))) * pilot_hp_max
	_took_damage = bool(rs.get("hurt", false)) or _hp_lost > 0.0
	var rparts = rs.get("parts", {})
	if typeof(rparts) == TYPE_DICTIONARY:
		for pk in rparts:
			_parts_got[String(pk)] = int(_parts_got.get(String(pk), 0)) + int(rparts[pk])
	_gems_got = maxi(int(rs.get("gems", 0)), 0)
	var rkb = rs.get("kills_by", {})
	if typeof(rkb) == TYPE_DICTIONARY:
		for kk in rkb:
			_kills_by[String(kk)] = int(_kills_by.get(String(kk), 0)) + int(rkb[kk])
	_abilities_used = maxi(int(rs.get("abilities", 0)), 0)
	wave_index = clampi(int(rs.get("wave", 0)), 0, maxi(waves.size() - 1, 0))

# THE WAVE TIMER'S LENGTH (Rudy 2026-12-02): none on stages 1-2 ("in the beginning you can play it that way") nor in
# Horde, Boss Rush, Expeditions, trials or the Try window; 20 s from stage 3, down to 12 s at stage 60. WAVE_T_EARLY /
# WAVE_T_LATE are dials for the simulator (SIM_WAVE_T=0 switches it off).
static var WAVE_T_EARLY := 20.0
static var WAVE_T_LATE := 12.0
static var WAVE_T_ON := true
func _wave_timer_len() -> float:
	if not WAVE_T_ON or horde or boss_rush or run_mode or _preview or _is_trial() or stage < 3:
		return 0.0
	return lerpf(WAVE_T_EARLY, WAVE_T_LATE, clampf(float(stage - 3) / 57.0, 0.0, 1.0))

func _wave_has_boss(i: int) -> bool:
	if i < 0 or i >= waves.size() or typeof(waves[i]) != TYPE_ARRAY:
		return false
	for e in waves[i]:
		if typeof(e) == TYPE_ARRAY and not (e as Array).is_empty() and StageData.is_boss(String(e[0])):
			return true
	return false

# THE ABILITY LESSON (Rudy 2026-12-02: "nobody knows what it is or what it's there for... at the end of stage 1, a rush
# of enemies, it slows down the fight, it glows with a pointing hand, asking you to click it, and people learn it on
# the spot"). Stage 1, Standard, once per save ("core_taught"; see LESSON_RETEACH_BUGS). As the last wave has arrived a rush of scouts comes
# in; when the sky is full the world slows almost to a stop, the button glows and an arrow points at it; the tap
# fires the ability and the world comes back to speed. The one time the fight screen gets something new on it.
var _lesson := 0          # 0 off, 1 waiting for the last wave, 2 the rush is coming in, 3 slowed, waiting for the tap, 4 done
var _lesson_t := 0.0
const LESSON_RUSH := 9
const LESSON_SLOW := 0.06
# CORE TAP (2026-12-04): the lesson is remembered as "core_taught" now (it points at the core). A save that took the OLD
# lesson ("ability_taught", the button bottom left) is shown it once more, on the core, in its next Standard campaign
# fight: no rush of scouts there, it waits for his move to be ready with LESSON_RETEACH_BUGS bugs in the sky
# (review 2026-12-04: the button simply vanished for those saves and nothing pointed at the core)
const LESSON_RETEACH_BUGS := 4

func _lesson_due() -> bool:
	if elite or horde or boss_rush or run_mode or daily or event_run or bounty != "" or _is_trial() or _preview:
		return false
	if not _ability_open():
		return false
	var sv: Dictionary = _read_save()
	if bool(sv.get("core_taught", false)):
		return false
	return stage == 1 or bool(sv.get("ability_taught", false))

func _lesson_step(delta: float) -> float:
	if _outro_t >= 0.0 or stage_cleared or game_over or ((_lesson == 2 or _lesson == 3) and enemies.is_empty()):
		_lesson = 4   # it can no longer be finished: never leave the world slowed (review 2026-12-02); not marked taught, so it comes again
		return delta
	match _lesson:
		1:
			if stage != 1:   # the re-teach for an old save (no rush): his move ready and bugs in the sky
				var up := 0
				for e in enemies:
					if float(e.pos.y) > 90.0 and not _is_boss(e) and e.type != "crate":
						up += 1
				if _ult_t <= 0.0 and up >= LESSON_RETEACH_BUGS and not auto_on:   # (not while AUTO plays: nobody is there to tap, overnight review 2026-12-05)
					_lesson = 3
					_lesson_t = 0.0
					Sfx.play("unlock")
			elif wave_index >= waves.size() - 1 and wave_queue.is_empty():
				for i in LESSON_RUSH:
					_spawn("scout", Vector2(FIELD_W * (0.12 + 0.76 * float(i) / float(LESSON_RUSH - 1)), -30.0 - 26.0 * float(i % 3)))
				_ult_t = 0.0   # ready for the lesson
				_lesson = 2
				_lesson_t = 0.0
		2:
			_lesson_t += delta
			var seen := 0
			for e in enemies:
				if float(e.pos.y) > 90.0:
					seen += 1
			if seen >= 6 or _lesson_t > 4.0:
				_lesson = 3
				_lesson_t = 0.0
				_ult_t = 0.0
				Sfx.play("unlock")
		3:
			if _ult_t > 0.0:   # it was fired (by the tap, or by AUTO)
				_lesson = 4
				_write_save({"core_taught": true})
				return delta
			if auto_on:   # AUTO switched on while the world waited: the world runs on (AUTO counts its tap in real time; the hand still points)
				return delta
			return delta * LESSON_SLOW
	return delta

var _lesson_hand: Texture2D = null
func _draw_lesson() -> void:
	var c := _core_eye()   # (CORE TAP: the lesson points at the core, where his move now fires)
	var t := float(Time.get_ticks_msec()) / 1000.0   # real time: the world itself is slowed
	var p: float = 0.5 + 0.5 * sin(t * 6.0)
	for k in 3:   # rings that swell out from the core
		var f: float = fposmod(t * 0.9 + float(k) / 3.0, 1.0)
		_hc.draw_arc(c, CORE_RING_OUT + 6.0 + 34.0 * f, 0.0, TAU, 48, Color(1.0, 0.86, 0.35, 0.7 * (1.0 - f)), 3.0, true)
	_hc.draw_arc(c, CORE_RING_OUT + 5.0, 0.0, TAU, 48, Color(1.0, 0.9, 0.45, 0.6 + 0.4 * p), 3.5, true)
	# Luna's pointing hand (2 Dec) bobbing down at the button; the plain arrow if the picture is missing
	var tip := c + Vector2(0, -36.0 - 8.0 * p)
	if _lesson_hand == null and ResourceLoader.exists("res://icons/tutorial_hand.png"):
		_lesson_hand = load("res://icons/tutorial_hand.png")
	if _lesson_hand != null:
		var hh := 84.0
		var hw := hh * float(_lesson_hand.get_width()) / float(_lesson_hand.get_height())
		_hc.draw_texture_rect(_lesson_hand, Rect2(tip.x - hw * 0.27, tip.y - hh, hw, hh), false)
		return
	var arrow := PackedVector2Array([tip, tip + Vector2(-14, -18), tip + Vector2(-5, -18), tip + Vector2(-5, -40), tip + Vector2(5, -40), tip + Vector2(5, -18), tip + Vector2(14, -18)])
	_hc.draw_colored_polygon(arrow, Color(1.0, 0.86, 0.35, 0.95))
	_hc.draw_polyline(arrow + PackedVector2Array([tip]), Color(0.1, 0.07, 0.02, 0.8), 1.5, true)

func _dbg_lesson() -> void:   # captures: CAP_CALL="_dbg_lesson": the lesson's slowed moment, straight away
	for i in LESSON_RUSH:
		_spawn("scout", Vector2(FIELD_W * (0.12 + 0.76 * float(i) / float(LESSON_RUSH - 1)), 140.0 + 30.0 * float(i % 3)))
	_ult_t = 0.0
	_lesson = 3

# capture hook (tools/dev/capture.gd CAP_CALL="_dbg_mx|all" or "_dbg_mx|shatter"): Luna s motion extras at once.
# all = a low shield (its cracks) with three ripples on it, sparks on a row of hits, the evolve burst on the hero,
# a boss landing s dust and the core s ready flare. shatter = the shield breaking.
func _dbg_mx(which: String = "all") -> void:
	wave_spawn_t = 999.0
	var sc := MotionFx.shield_col(elite, _theme_col)
	if which == "glint":   # a pick of three, the middle one taken half a second later (its shine sweeps as it leaves)
		_dbg_cards("burst_fire,rapid_pulse,far_reach")
		get_tree().create_timer(0.5).timeout.connect(func(): _pick_card("rapid_pulse"))
		return
	if which == "shatter":
		shield = 0.0
		_mx.shatter(Vector2(FIELD_W * 0.5, BASE_Y), DOME_RX, DOME_RY, sc)
		return
	shield = shield_max * 0.15
	hit_t = 0.0
	for i in 3:
		_mx.ripple(Vector2(FIELD_W * (0.2 + 0.3 * i), BASE_Y - DOME_RY * (0.95 if i == 1 else 0.82)), sc)   # on the dome s rim, where bugs reach it
	var cols := [Color.WHITE, Color(1.0, 0.6, 0.3), Color(0.6, 0.9, 1.0), Color(0.7, 1.0, 0.5)]
	for i in 4:
		_mx.spark(Vector2(90.0 + 100.0 * i, 380.0), Color(cols[i]), 34.0)
	_mx.evolve(0.0)
	_mx.dust(Vector2(FIELD_W * 0.5, 210.0), Color(0.9, 0.5, 1.0).lerp(Color.WHITE, 0.5))
	_mx.flare()

# captures (CAP_CALL="_dbg_shot_order", REVIEW-gameplay-polish.md): enemy shots over a row of bugs, over a band of
# fire and next to the hero, and the Spitters' warning rings closing; again every 0.3 s
func _dbg_shot_order() -> void:
	wave_spawn_t = 999.0
	enemies.clear()
	soldier_pos = Vector2(240.0, 650.0)
	for i in 6:
		var e := _make_enemy("spitter" if i % 2 == 0 else "scout", Vector2(70.0 + 68.0 * i, 440.0))
		e.erase("variant")
		e.erase("shield_hp")
		e.hp_max = 999999.0
		e.hp = 999999.0
		e["dummy"] = 90 + i
		e["home"] = Vector2(e.pos)
		e.fire_t = 0.2 if i % 2 == 0 else 9.0   # the Spitters' warning ring is closing
		enemies.append(e)
	_fire_patches.clear()
	for i in 3:
		_fire_patches.append({"pos": Vector2(120.0 + 120.0 * i, 560.0), "life": 99.0, "max": 99.0, "r": 60.0, "ph": float(i)})
	enemy_bullets.clear()
	var kinds := ["goo", "lava", "rivet", "poison", "bossgoo", "goo"]
	for i in 6:
		enemy_bullets.append({"pos": Vector2(70.0 + 68.0 * i, 446.0), "vel": Vector2(0.0, 1.0), "kind": kinds[i], "ph": float(i), "boss": false})
		enemy_bullets.append({"pos": Vector2(90.0 + 60.0 * i, 562.0), "vel": Vector2(0.0, 1.0), "kind": kinds[i], "ph": float(i) + 1.0, "boss": false})
	enemy_bullets.append({"pos": soldier_pos + Vector2(24.0, -6.0), "vel": Vector2(0.0, 1.0), "kind": "goo", "ph": 0.0, "boss": false})
	get_tree().create_timer(0.3).timeout.connect(_dbg_shot_order)

# ------------------------------------------------------------------ HERO CHIPS (hero_chips.gd, plan section 6)
# The perks in his slots, read once as the fight starts. Nothing is shown for them on the fight screen.
var _hc_still := 0.0        # Steady Aim: the damage share while he holds still
var _hc_still_t := 0.0       # how long he has held still
var _hc_last := Vector2.ZERO
var _hc_low := 0.0           # Last Line: bugs in the lower third of the sky
var _hc_boss := 0.0          # Boss Breaker
var _hc_evade := 0.0         # Evasive: this share of enemy hits miss
var _hc_evaded := false      # set by _hurt_pilot when Evasive made the last hit miss (the escort dive reads it)
var _hc_long := 1.0          # Long Burst: his ability runs this much longer
var _hc_first := 1.0         # Head Start: the first card pick's gem XP
var _hc_tap := 0             # Double Tap: an extra shot every Nth volley (0 = none)
const HC_STILL_T := 0.25     # held still this long counts as "still"
const HC_LOW_Y := 2.0 / 3.0  # the lower third of the sky (from the top to the base line)

func _hero_chips_setup(sv: Dictionary) -> void:
	var hl: Dictionary = HeroChips.live(sv, _hero_id)
	_crit_rate += float(hl.crit)
	_crit_dmg += float(hl.crit_dmg)
	if float(hl.hp) > 0.0:
		pilot_hp_max = roundf(pilot_hp_max * (1.0 + float(hl.hp)))
		pilot_hp = pilot_hp_max
	if float(hl.magnet) > 0.0:
		_magnet_base *= 1.0 + float(hl.magnet)
		magnet_radius = _magnet_base
	_gem_xp_mult *= 1.0 + float(hl.xp)
	if float(hl.planet) > 0.0 and _elem_mult > 1.0:   # Planet Hunter: only where his element is strong
		damage_mult *= 1.0 + float(hl.planet)
	_hc_still = float(hl.still)
	_hc_still_t = 0.0
	_hc_last = soldier_pos
	_hc_low = float(hl.low)
	_hc_boss = float(hl.boss)
	_hc_evade = float(hl.evade)
	_hc_long = 1.0 + float(hl.ability)
	_hc_first = 1.0 - float(hl.first_pick)
	_hc_tap = int(hl.tap)

# the hero chips' share on one of his shots hitting `e`
func _hc_hit(e: Dictionary) -> float:
	var m := 1.0
	if _hc_still > 0.0 and _hc_still_t >= HC_STILL_T:
		m += _hc_still
	if _hc_low > 0.0 and float(Vector2(e.pos).y) >= BASE_Y * HC_LOW_Y:
		m += _hc_low
	if _hc_boss > 0.0 and _is_boss(e):
		m += _hc_boss
	return m

# Steady Aim's clock: still while he has not moved more than a hair since the last frame
func _hc_motion(delta: float) -> void:
	if _hc_still <= 0.0:
		return
	if soldier_pos.distance_squared_to(_hc_last) < 0.25:
		_hc_still_t += delta
	else:
		_hc_still_t = 0.0
	_hc_last = soldier_pos

# Double Tap: on every Nth volley one more copy of the main shot leaves beside it. It counts for nothing
# else (no weapon chip trick on it, no shot counted)
func _hc_double_tap(main_nb: Dictionary) -> void:
	if _hc_tap <= 0 or _echo or main_nb.is_empty() or _volley_n % _hc_tap != 0:
		return
	var tb: Dictionary = main_nb.duplicate(true)
	tb.erase("chip")
	tb.vel = Vector2(tb.vel).rotated(-0.07)
	tb.pos = Vector2(tb.pos) + Vector2(-10.0, 0.0)
	tb["lane"] = 40
	bullets.append(tb)

# ==== KEEP THE PROMISES (LONGEVITY-MAP.md item 3, 2026-12-04) ====
# The third star / Today's Mission step 3 / the event's +5 read the SHARE of his health lost in this fight (all he
# lost, healed or not, over his full health), checked against Promotion.UNTOUCHED_SHARE (Promotion.untouched).
func _hp_share() -> float:
	return _hp_lost / maxf(pilot_hp_max, 1.0)

# THE LV.95 VETERAN EDGE (Heroes.MILESTONE_TOP, VETERAN_CHIP): one more chip in his own style rides with the chips in
# his weapon, half again as seldom as that chip fitted. The chip code above does the rest (its effect, its flash).
func _veteran_edge(gs: Dictionary) -> void:
	if float(gs.get("veteran", 0.0)) <= 0.0:
		return
	var id := Heroes.veteran_chip(_hero_id)
	if not Chips.CHIPS.has(id):
		return
	var every := Chips.every(id, String(GearData.WEAPON_CLASS.get(weapon_id, "main")), _hero_id)
	_chips.append({"id": id, "every": maxi(2, roundi(float(every) * Heroes.VETERAN_EVERY_K)), "veteran": true})
# ==== HEAT (LONGEVITY-MAP.md item 6; heat.gd has the rules, REVIEW-fz-heat.md the numbers) ====
# A plain Campaign stage on a planet whose ten stages are all cleared is played at the planet's chosen Heat:
# more bugs (_heat_n on the count, the pace and the field cap; the crowd read at the Heat's "like stage" in _crowd),
# their health from that like stage (_heat_hp_k in _hp_mult; never harder hits), the step's fixed twists (Heat.mods),
# coins and parts x Heat.pay. The boss stage at a new step clears it once (Heat.won): its reward on the end card.
# Nothing is added to the fight screen: the menus (Campaign) and the end card show the Heat.
var heat := 0                  # the Heat of this fight (0 = off)
var _heat_top := 0             # the best stage cleared: the "like stage" grows toward it
var _heat_hp_k := 1.0          # bug health against the plain stage
var _heat_got := {}            # a step cleared the first time: {"step", "reward", "badge"} (the end card)

func _heat_load(d: Dictionary) -> void:
	heat = 0
	_heat_top = Heat.top(d)
	if not (_preview or elite or horde or run_mode or event_run or boss_rush or daily or bounty != "" or promo >= 0 or not etrial.is_empty()):
		heat = Heat.for_fight(d, stage)
		# a fight resumed after a crash keeps the Heat it was fought at: a pick changed in between (Campaign's +/-)
		# would make the rest easier, or clear a step whose earlier waves were never fought at it (overnight save review)
		if _resume.has("heat") and Heat.cleared(d, Heat.planet_of(stage)):
			heat = clampi(int(_resume.get("heat", 0)), 0, Heat.MAX)
	# the like stage's health through EVERY stage dial _hp_mult reads (as Horde and Boss Rush do, _fz_stage_hp): the
	# hp curve alone left _no_turret_hp and _tough at the planet's own low stage, so planet 1 at Heat was about 1.5x
	# tougher than the "Like stage N" the sheet says (overnight modes review, finding 1)
	_heat_hp_k = (_fz_stage_hp(roundi(Heat.like_stage(stage, heat, _heat_top))) / maxf(_fz_stage_hp(stage), 0.001)) if heat > 0 else 1.0

func _heat_n() -> float:
	return Heat.count(heat)

# HEAT's FRAME-RATE CEILING (overnight fight + modes reviews, 2026-12-05; both found it): Heat read the crowd at its
# like stage (up to about 70) and then multiplied the count, the pace AND the field cap by Heat.count again, so Heat 10
# let about 130 bugs on at once against about 68 on stage 60. The sky of a Heat fight now holds no more than the plain
# campaign's fullest sky (the field cap of stage HEAT_CAP_STAGE): the waves keep every bug (count, health and pay
# untouched), past the ceiling they wait their turn, and a group is cut to the room left. Plain fights are untouched.
const HEAT_CAP_STAGE := 60
func _field_top() -> int:
	return roundi(lerpf(1.0, float(CROWD_CAP), _crowd_k(float(HEAT_CAP_STAGE))))

func _heat_room(n: int) -> int:   # a group to spawn, cut to the room left under the ceiling (Heat fights only)
	if heat <= 0:
		return n
	# (second look 2026-12-05) 0 when the sky is full: it used to let 1 through every time, so a tick's second
	# formation and a wedge's escort went 1-2 over the ceiling (75 seen against 69). Callers spawn nothing on 0.
	return clampi(_field_top() - enemies.size(), 0, maxi(n, 0))

func _field_cap() -> int:   # with this many bugs on the field the next group waits
	var cap := roundi(_crowd(float(CROWD_CAP)) * _heat_n())
	if heat > 0:
		cap = mini(cap, _field_top())
	return cap

func _heat_crowd_stage() -> float:
	return Heat.like_stage(stage, heat, _heat_top)

func _heat_parts() -> void:
	if heat <= 0:
		return
	for k in _parts_got:
		_parts_got[k] = roundi(float(int(_parts_got[k])) * Heat.pay(heat))

func _heat_end(d: Dictionary, won: bool, patch: Dictionary) -> void:
	_heat_got = {}
	if not won or heat <= 0:
		return
	_heat_got = Heat.won(d, stage, heat)
	if _heat_got.is_empty():
		return
	patch["heat"] = d.get("heat", {})
	patch["materials"] = Materials.read(d)

# the end card's line: HEAT n CLEARED, its badge on 5 and 10 (the placeholder trophies until Luna paints the Heat
# badges), and what it paid
func _heat_row() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var step := int(_heat_got.get("step", 0))
	var l := UIKit.label("HEAT %d\nCLEARED" % step, 14, Heat.COL, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_font_override("font", title_font)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(l)
	if bool(_heat_got.get("badge", false)):
		var bt := TextureRect.new()
		bt.texture = UIKit.ic(Heat.badge_icon(step))
		bt.custom_minimum_size = Vector2(34, 34)
		bt.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bt.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(bt)
	var rw: Dictionary = _heat_got.get("reward", {})
	for k in rw:
		row.add_child(_loot_tile(Materials.icon(String(k)), "+%s" % UIKit.num(int(rw[k])), UIKit.GOLD, Materials.name_of(String(k))))
	return row

# ======================================================================== SET-PIECES
# (SETTLED-2026-12-05.md "Set-pieces", RESEARCH-ROSTER-SKINS-ENEMIES.md idea 7, REVIEW-set-pieces.md.)
# "A lull, then a burst" (Survivor.io, Vampire Survivors): once a planet, on CAMPAIGN planets 1, 3 and 6, in one late
# wave of one stage (SP_STAGE: the stage before the planet's boss; the wave that leaves SP_WAVES_LEFT to play, counting
# itself). Never in an Expedition, Horde, Boss Rush, a rank or element trial, the daily, an event, a bounty or the Try
# window (_sp_kind). No text on the fight screen: light, motion and a hum. Every hit is a normal shot's size.
#   THE HUSH, the same every time: the sky dims (SP_DIM), a low hum (Sfx "sp_hum"), SP_HUSH s with no new bug.
#   HIVE, THE SWARM RING: in the hush a lighter arc drifts down the ring's path to where the gap will be (out to one
#     side, at his height); then RING_N weak Scouts make a ring round him at the screen's edges and close in (RING_V
#     px/s) straight toward its middle, so the gap HOLDS; each Scout shot down leaves its own hole. One that touches
#     him bursts on him: a normal shot. At RING_END the ring breaks and its Scouts scatter as ordinary bugs.
#     THE FLOOR (smoke): from the far side, SPOT_REACT s late, at the slowest hero's autopilot speed, he is out through
#     the gap with RING_SPARE px of room.
#   MAGMA, THE METEOR LANE: MET_WAVES waves of meteors cross the sky on the diagonal (the first lane aimed at him, a
#     second crossing it from the other side). Each lane is a row of target circles (the spotters' grammar, at this
#     planet's SPOT_T) that close as the meteor reaches them. A meteor has health: shot down, the Cinder Flies riding
#     it drop off as ordinary bugs; if not, it breaks on the shield (a crash's damage) and they hop off there. On him:
#     a normal shot, once. The picture is cut from Luna's Ember Crossing painting (tools/cut_meteor.gd, fx/meteor.png).
#   SENTINEL, THE FIRING LINE: the lights cut (SP_DIM_LINE); LINE_N Gunners slide in at the top; each shows a thin
#     lock-on line for LINE_LOCK s, then a solid beam sweeps slowly LINE_ARC either side of straight down; the two
#     pairs take turns, so there is always room between. A pass hits once, a normal shot, and a beam NEVER turns solid
#     without its thin line first. While the line is up the wave's bugs come LINE_THIN times further apart. The Gunners
#     can be shot down; the rest leave after LINE_ROUNDS beams.
# The autopilot and the test player read all of it (_sp_threat, _sp_goal_x) as they read the target circles.
static var SET_PIECES: bool = OS.get_environment("SIM_SP") != "0"   # a dial for the simulator: SIM_SP=0 plays the stages without them
const SP_STAGE := {9: "hive", 29: "magma", 59: "sentinel"}   # the stage before each planet's boss (odd: no young boss in it)
const SP_WAVES_LEFT := 3      # stage 9: wave 9 of 11; stages 29 and 59: wave 14 of 16
const SP_HUSH := 3.0
const SP_DIM := 0.6
const SP_DIM_LINE := 0.78     # the firing line: the lights cut harder
const SP_DIM_COL := Color(0.0, 0.01, 0.035)
const RING_N := 26
const RING_GAP := 0.38        # half the gap (radians): about 110 px across where the ring passes the screen's edge
const RING_FLAT := 0.4        # below this (sine of the angle under his height) the ring is pressed flat over the base
const RING_R0 := 300.0        # it forms just past the screen's sides
const RING_END := 12.0         # it closes right in: whoever is still inside is caught
const RING_V := 40.0          # px a second it closes (7 s from forming to breaking)
const RING_HP := 0.6          # of a Scout's health
const RING_TOUCH := 12.0      # his half-size for a touch (plus the bug's)
const RING_DRIFT := 1.2       # radians the gap's arc drifts down in the hush
const RING_SHOW := 205.0      # the arc is drawn no further out than this (on the screen)
const RING_SAFE := 130.0      # in the gap's sector this far from the middle the Scouts at its edges pass him by
const RING_SPARE := 8.0       # THE FLOOR: the least room between him and the nearest Scout on the way out
const RING_COL := Color(0.72, 1.0, 0.55)
const MET_WAVES := 4
const MET_EVERY := 3.4        # s between the waves of meteors
const MET_V := 290.0
const MET_R := 20.0
const MET_HP := 1.0           # of a Crust Back's health
const MET_RIDERS := 2
const MET_STEP := 76.0        # px between the circles of a lane
const MET_TOP := 150.0        # the first circle of a lane no higher than this
const MET_THIN := 2.0
const MET_HEAD := Vector2(0.249, 0.185)   # the rock's middle on fx/meteor.png (tools/cut_meteor.gd prints it)
const MET_PIC_ANG := -2.264   # the way the meteor flies on her picture (up and left)
const MET_ROCK := 46.0        # the rock's width on screen
const MET_ROCK_PIC := 0.29    # ... and on the cut picture, as a share of its width
const LINE_N := 4
const LINE_IN := 0.9          # s the Gunners take to slide in
const LINE_LOCK := 1.1        # s of thin lock-on line before a beam
const LINE_SWEEP := 2.6       # s a beam sweeps
const LINE_REST := 1.0
const LINE_ARC := 0.2         # radians either side of straight down (about 110 px either side at his height)
const LINE_ROUNDS := 3
const LINE_HALF := 13.0       # a beam's touch, either side of its middle (as the Sentinel's)
const LINE_THIN := 2.5
const LINE_HP := 5.0          # of a Gunner's health. Shielded until its first beam (_can_hurt): at 2.5 and no shield a stage-59 kit shot
# (the firing line, LINE_HP:) all four down before most had fired once (1 beam of 12); 8 alone still left 1 to 3
const LINE_Y := 140.0         # under the top bar and the planet's crown, where they read
const LINE_COL := Color(1.0, 0.22, 0.3)
var _sp := {}                 # the set-piece under way: {k, ph "hush" | "go", t, side, c, r, w, lanes}
var _sp_done := false         # this fight's has come (once)
var _sp_fade := 0.0           # the dim easing out after the end
var _met_tex: Texture2D = null

# the set-piece this fight can have ("" = none)
func _sp_kind() -> String:
	if not SET_PIECES or _preview or horde or boss_rush or run_mode or _is_trial():
		return ""
	return String(SP_STAGE.get(stage, ""))

func _sp_wave() -> int:
	return maxi(waves.size() - SP_WAVES_LEFT, 0)

func _sp_reset() -> void:
	_sp = {}
	_sp_done = false
	_sp_fade = 0.0

# a wave has begun (_start_wave): is it the one?
func _sp_check() -> void:
	if _sp_done or not _sp.is_empty() or wave_index != _sp_wave():
		return
	var k := _sp_kind()
	if k != "":
		_sp_start(k)

func _sp_start(k: String) -> void:
	_sp_done = true
	_sp = {"k": k, "ph": "hush", "t": 0.0, "side": -1.0 if rng.randf() < 0.5 else 1.0, "c": Vector2(FIELD_W * 0.5, _ring_cy()), "r": RING_R0, "w": 0, "lanes": []}
	_runner_due.clear()   # (no runner's lane through the quiet)
	_ways_count("sp_" + k)
	Sfx.play("sp_hum")

func _sp_end() -> void:
	_sp_fade = _sp_dim()
	_sp = {}

# no new bug from the wave: the hush, and the ring while it closes
func _sp_hold() -> bool:
	return not _sp.is_empty() and (String(_sp.ph) == "hush" or String(_sp.k) == "hive")

# the wave's bugs come this many times further apart (the meteors, the firing line)
func _sp_thin() -> float:
	if _sp.is_empty() or String(_sp.ph) != "go":
		return 1.0
	return MET_THIN if String(_sp.k) == "magma" else (LINE_THIN if String(_sp.k) == "sentinel" else 1.0)

func _sp_tick(delta: float) -> void:
	_sp_fade = maxf(_sp_fade - delta * 0.8, 0.0)
	if _sp.is_empty():
		return
	_sp.t = float(_sp.t) + delta
	if String(_sp.ph) == "hush":
		if String(_sp.k) == "hive":
			_sp.c = Vector2(FIELD_W * 0.5, _ring_cy())   # the ring settles on his height until it forms
		if float(_sp.t) >= SP_HUSH:
			_sp.ph = "go"
			_sp.t = 0.0
			match String(_sp.k):
				"hive":
					_ring_form()
				"sentinel":
					_line_form()
		return
	match String(_sp.k):
		"hive":
			_ring_tick(delta)
		"magma":
			_met_tick(delta)
		"sentinel":
			_line_tick(delta)

# one of its bugs, each frame (_update_enemies)
func _sp_move(e: Dictionary, delta: float) -> void:
	var kind := String(e.sp)
	if kind == "flee":   # the broken ring's Scouts, leaving
		_ring_flee(e, delta)
		return
	if _sp.is_empty():   # the set-piece was swept away (a new stage in the scene): its bugs go
		if kind == "ring":
			e["sp_gone"] = true
		elif kind == "met":
			_met_drop(e, false)
			e["sp_gone"] = true
		else:
			e["sp_gone"] = true
		return
	match kind:
		"ring":
			e.pos = _ring_at(float(e.ra), float(_sp.r)) + Vector2(cos(float(e.t) * 3.4 + float(e.ph)), sin(float(e.t) * 2.9 + float(e.ph))) * 3.0
			if float(e.hp) > 0.0 and not e.has("sp_miss") and Vector2(e.pos).distance_to(soldier_pos) < float(e.r) + RING_TOUCH:
				var could: bool = inv_t <= 0.0
				_hc_evaded = false
				if _hurt_pilot(GOO_DMG):   # it bursts on him: a normal shot's hit
					if could:
						stat_hit_bullet += 1
					e["sp_gone"] = true
					_ways_count("sp_ring_hits")
					_burst(Vector2(e.pos), 14.0, RING_COL, 8)
				elif _hc_evaded:
					e["sp_miss"] = true   # Evasive made this Scout miss: one roll a Scout, not one a frame (as an escort's dive)
		"met":
			_met_move(e, delta)
		"tur":
			_line_move(e, delta)

# ---- the swarm ring
func _ring_cy() -> float:
	return clampf(soldier_pos.y, 200.0, BASE_Y - 160.0)

# a point of the ring: a true circle above and round the sides (the gap's part); below RING_FLAT its lowest part is
# pressed flat, so it never reaches into the base
func _ring_at(a: float, r: float) -> Vector2:
	return Vector2(_sp.c) + Vector2(cos(a), _ring_low(sin(a))) * r

func _ring_low(s: float) -> float:
	if s <= RING_FLAT:
		return s
	var smax: float = clampf((BASE_Y - 62.0 - Vector2(_sp.c).y) / RING_R0, RING_FLAT + 0.01, 1.0)   # (its lowest Scouts just reach his lowest line: no slipping under it)
	return RING_FLAT + (s - RING_FLAT) * (smax - RING_FLAT) / (1.0 - RING_FLAT)

# the gap's middle: straight out to one side at his height; in the hush it drifts down the ring's path to there
func _ring_gap_a() -> float:
	var a0: float = 0.0 if float(_sp.side) > 0.0 else PI
	if String(_sp.ph) == "hush":
		return a0 - RING_DRIFT * (1.0 - smoothstep(0.0, SP_HUSH * 0.85, float(_sp.t))) * float(_sp.side)
	return a0

func _ring_form() -> void:
	var ga: float = _ring_gap_a()
	var span: float = TAU - 2.0 * RING_GAP
	var mine: Array = []   # (review: the autopilot reads the ring 15 times a spot it weighs: its Scouts are kept apart, not looked for among all the bugs)
	for i in RING_N:
		var a: float = ga + RING_GAP + span * (float(i) + 0.5) / float(RING_N)
		var e := _make_enemy("scout", _ring_at(a, RING_R0), true)
		e.hp = float(e.hp) * RING_HP
		e.hp_max = float(e.hp_max) * RING_HP
		e["sp"] = "ring"
		e["ra"] = a
		e["ru"] = Vector2(cos(a), _ring_low(sin(a)))   # its place on the ring at radius 1 (the middle and the pressing stay fixed once formed)
		mine.append(e)
		enemies.append(e)
	_sp["ring"] = mine
	Sfx.play("boss", 1.6)

func _ring_tick(delta: float) -> void:
	_sp.r = maxf(float(_sp.r) - RING_V * delta, RING_END)
	var left := 0
	for e in enemies:
		if String(e.get("sp", "")) == "ring" and float(e.hp) > 0.0 and not e.has("sp_gone"):
			left += 1
	if left == 0 or float(_sp.r) <= RING_END:
		for e in enemies:
			if String(e.get("sp", "")) == "ring":
				_ring_free(e)
		_sp_end()

# the ring breaks: the swarm scatters up and away off the top of the sky (it can still be shot on its way). It must not
# fall on the base: let go just over the shield as ordinary Scouts, 20-odd of them crashed at once and the base fell
# in the next wave (balance_sim, human player, stage 9: 3 losses in 6, all in wave 10)
func _ring_free(e: Dictionary) -> void:
	var c: Vector2 = _sp.get("c", Vector2(FIELD_W * 0.5, BASE_Y - 200.0))
	var out: Vector2 = (Vector2(e.pos) - c).normalized()
	e.erase("ra")
	e["sp"] = "flee"
	e["flee_v"] = Vector2(out.x * 70.0 + rng.randf_range(-40.0, 40.0), -rng.randf_range(300.0, 380.0))
	_ways_count("sp_ring_fled")

func _ring_flee(e: Dictionary, delta: float) -> void:
	e.pos = Vector2(e.pos) + Vector2(e.flee_v) * delta
	if float(e.pos.y) < -50.0:
		e["sp_gone"] = true

# is p outside the ring (with a margin)? Below, the pressed part found by halving (the ring's point that lies the same
# way from its middle as p)
func _ring_out(p: Vector2, r: float) -> bool:
	var q: Vector2 = p - Vector2(_sp.c)
	if q.y <= 0.0:
		return q.length() > r + 24.0
	var want: float = atan2(q.y, absf(q.x))
	var lo := 0.0
	var hi := PI * 0.5
	for i in 14:
		var mid: float = (lo + hi) * 0.5
		if atan2(_ring_low(sin(mid)), cos(mid)) < want:
			lo = mid
		else:
			hi = mid
	var on: Vector2 = Vector2(cos(lo), _ring_low(sin(lo))) * r
	return q.length() > on.length() + 24.0

# in the gap's sector, far enough out that the Scouts at its edges pass him by
func _ring_in_gap(p: Vector2) -> bool:
	var q: Vector2 = p - Vector2(_sp.c)
	return q.length() >= RING_SAFE and absf(angle_difference(q.angle(), _ring_gap_a())) < RING_GAP * 0.6

# ---- the meteor lane
func _met_tick(delta: float) -> void:
	var w: int = int(_sp.w)
	if w < MET_WAVES and float(_sp.t) >= MET_EVERY * float(w):
		_sp.w = w + 1
		var ln: Dictionary = _met_lane(true, -1.0, 0.0)
		if w > 0:   # from the second wave a second lane crosses the first from the other side
			_met_lane(false, float(ln.hx), float(ln.sx))
		Sfx.play("warn")
	var live: Array = []
	for ln in _sp.lanes:
		ln.lt = float(ln.lt) + delta
		if not bool(ln.done):
			live.append(ln)
	_sp.lanes = live
	if int(_sp.w) >= MET_WAVES and live.is_empty():
		_sp_end()

# a lane: through him (aim) or, from the other side, 170 px or more from the first lane at his height
func _met_lane(aim: bool, other_x: float, other_side: float) -> Dictionary:
	var ys := -50.0
	var ye: float = BASE_Y - DOME_RY - 6.0
	var hy: float = minf(soldier_pos.y, ye - 30.0)
	var hx: float = clampf(soldier_pos.x, 40.0, FIELD_W - 40.0)
	if not aim:
		var opts: Array = []
		for dx in [-170.0, -230.0, 170.0, 230.0]:
			if other_x + dx >= 40.0 and other_x + dx <= FIELD_W - 40.0:
				opts.append(other_x + dx)
		hx = float(opts[rng.randi() % opts.size()]) if not opts.is_empty() else FIELD_W - other_x
	var sx: float = 1.0 if hx > FIELD_W * 0.5 else -1.0   # comes from the far side: the lane is a real diagonal
	if not aim and other_side != 0.0:
		sx = -other_side   # the second lane crosses the first
	var k: float = rng.randf_range(0.42, 0.6)   # px across a px down (23 to 31 degrees off straight)
	# (review: it must end on the shield INSIDE the screen. Past a hero near a side and high up, the lane ran on off the
	# screen's edge (to x 600 from a hero at 440, 400) and "broke on the shield" out there, unseen, and hurt the base: a
	# lane that would leave the field is drawn steeper instead)
	var room: float = (FIELD_W - 24.0 - hx) if sx > 0.0 else (hx - 24.0)
	k = minf(k, maxf(room, 0.0) / maxf(ye - hy, 1.0))
	var a := Vector2(hx - sx * k * (hy - ys), ys)
	var b := Vector2(a.x + sx * k * (ye - ys), ye)
	var dir: Vector2 = (b - a).normalized()
	var length: float = a.distance_to(b)
	var tm: float = float(SPOT_T[_spot_pi()])   # this planet's circle time
	var s0: float = (MET_TOP - ys) / dir.y
	var lead: float = maxf(tm - s0 / MET_V, 0.0)
	var circ: Array = []
	var s: float = s0
	while s < length - 10.0:
		circ.append({"pos": a + dir * s, "at": lead + s / MET_V})
		s += MET_STEP
	var ln := {"a": a, "b": b, "dir": dir, "len": length, "lt": 0.0, "lead": lead, "T": tm, "circ": circ, "done": false, "hx": hx, "sx": sx}
	var e := _make_enemy("crust", a - dir * MET_V * lead, true)
	e.hp = float(e.hp) * MET_HP
	e.hp_max = float(e.hp_max) * MET_HP
	e.r = MET_R
	e["sp"] = "met"
	e["lane"] = ln
	var riders: Array = []
	for i in MET_RIDERS:
		var rd := _make_enemy("cinder", Vector2(e.pos), true)
		rd["dscale"] = 0.62
		riders.append(rd)
	e["riders"] = riders
	enemies.append(e)
	_sp.lanes.append(ln)
	_ways_count("sp_meteors")
	return ln

func _met_rider_at(e: Dictionary, i: int) -> Vector2:
	var dir: Vector2 = Vector2(e.lane.dir)
	var side := Vector2(-dir.y, dir.x)
	return Vector2(e.pos) - dir * 6.0 + side * (13.0 if i == 0 else -13.0) + Vector2(0.0, -4.0) * sin(float(e.t) * 9.0 + float(i))

func _met_move(e: Dictionary, _delta: float) -> void:
	var ln: Dictionary = e.lane
	var s: float = MET_V * (float(ln.lt) - float(ln.lead))
	e.pos = Vector2(ln.a) + Vector2(ln.dir) * s
	var riders: Array = e.riders
	for i in riders.size():
		riders[i].pos = _met_rider_at(e, i)
		riders[i].t = float(e.t)
	if not e.has("hit_him") and float(e.hp) > 0.0 and Vector2(e.pos).distance_to(soldier_pos) < MET_R + 14.0:
		var could: bool = inv_t <= 0.0
		_hc_evaded = false
		if _hurt_pilot(GOO_DMG):   # a normal shot's hit, once
			e["hit_him"] = true
			if could:
				stat_hit_bullet += 1
			_ways_count("sp_meteor_hits")
		elif _hc_evaded:
			e["hit_him"] = true   # Evasive made it miss: one roll a meteor, not one a frame
	if s >= float(ln.len) and float(e.hp) > 0.0:   # it reaches the shield: it breaks there, and its riders hop off
		_burst(Vector2(e.pos), 26.0, Color(1.0, 0.55, 0.2), 14)
		shake = maxf(shake, 0.4)
		_hurt_base(float(StageData.ENEMIES["crust"].get("base_dmg", 10.0)))
		_met_drop(e, true)
		e["sp_gone"] = true
		ln.done = true
		_ways_count("sp_meteors_landed")

# its riders become ordinary Cinder Flies where it is (shot down: they tumble off; landed: they hop up off the shield)
func _met_drop(e: Dictionary, landed: bool) -> void:
	var riders: Array = e.get("riders", [])
	for i in riders.size():
		var rd: Dictionary = riders[i]
		rd.pos = _met_rider_at(e, i) if e.has("lane") else Vector2(e.pos)
		rd.erase("dscale")
		rd.state = "hatch"
		rd.t = 0.0
		rd.vel = Vector2(rng.randf_range(-110.0, 110.0), -rng.randf_range(200.0, 260.0) if landed else -rng.randf_range(40.0, 120.0))
		spawned.append(rd)
		_ways_count("sp_riders_landed" if landed else "sp_riders_dropped")
	e["riders"] = []
	if e.has("lane"):
		e.lane.done = true

func _met_draw(e: Dictionary) -> void:
	var dir: Vector2 = Vector2(e.lane.dir)
	if _met_tex != null:
		var w: float = MET_ROCK / MET_ROCK_PIC
		var sc: float = w / float(_met_tex.get_width())
		var flick: float = 1.0 + 0.06 * sin(time_alive * 31.0 + float(e.ph))
		var lit: float = clampf(1.0 + 1.6 * float(e.get("hit_t", 0.0)) / HIT_FLINCH_T, 1.0, 2.6)   # it flashes on a hit, as a bug does
		draw_set_transform(Vector2(e.pos), dir.angle() - MET_PIC_ANG, Vector2(sc, sc) * flick)
		draw_texture_rect(_met_tex, Rect2(-Vector2(_met_tex.get_size()) * MET_HEAD, _met_tex.get_size()), false, Color(lit, lit, lit))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:   # (no picture: a dark rock with a hot rim)
		Backdrop.dot(self, Vector2(e.pos), MET_R, Color(0.25, 0.14, 0.1))
		draw_arc(Vector2(e.pos), MET_R, 0.0, TAU, 24, Color(1.0, 0.55, 0.2, 0.8), 2.0, true)
	for rd in e.get("riders", []):
		_draw_enemy(rd)
	if float(e.hp) < float(e.hp_max):   # its health, as any bug's
		var bw := 34.0
		var bp: Vector2 = Vector2(e.pos) + Vector2(-bw * 0.5, -MET_R - 12.0)
		draw_rect(Rect2(bp, Vector2(bw, 3.0)), Color(0, 0, 0, 0.55))
		draw_rect(Rect2(bp, Vector2(bw * clampf(float(e.hp) / float(e.hp_max), 0.0, 1.0), 3.0)), Color(1.0, 0.6, 0.25))

# ---- the firing line
func _line_form() -> void:
	var cyc: float = LINE_LOCK + LINE_SWEEP + LINE_REST
	var mine: Array = []   # (kept apart for the autopilot, as the ring's Scouts)
	for i in LINE_N:
		var x: float = FIELD_W * (float(i) + 0.5) / float(LINE_N)
		var e := _make_enemy("gunner", Vector2(x, -60.0), true)
		e.hp = float(e.hp) * LINE_HP
		e.hp_max = float(e.hp_max) * LINE_HP
		e["sp"] = "tur"
		e["home"] = Vector2(x, LINE_Y)
		e.fire_t = 99.0   # (it never fires its ordinary shot: its pod stays still)
		var pair: int = i % 2
		e["bm"] = {"ph": "wait", "t": LINE_IN + 0.2 + float(pair) * cyc * 0.5, "n": 0, "dir": 1.0 if pair == 0 else -1.0, "hit": false, "locked": 0.0}
		mine.append(e)
		enemies.append(e)
	_sp["tur"] = mine
	Sfx.play("boss", 0.8)

func _line_tick(_delta: float) -> void:
	var left := 0
	for e in enemies:
		if String(e.get("sp", "")) == "tur" and float(e.hp) > 0.0 and not e.has("sp_gone"):
			left += 1
	if left == 0 and float(_sp.t) > 0.5:
		_sp_end()

func _line_eye(e: Dictionary) -> Vector2:
	return Vector2(e.pos) + Vector2(0.0, 20.0)

func _line_dir(a: float) -> Vector2:   # a beam's way at angle a (0 = straight down, + = to the right)
	return Vector2(sin(a), cos(a))

# the beam's angle tau s from now, or INF when it will not be firing then
func _line_ang_at(e: Dictionary, tau: float) -> float:
	var bm: Dictionary = e.bm
	var u := -1.0
	if String(bm.ph) == "lock":
		u = (tau - float(bm.t)) / LINE_SWEEP
	elif String(bm.ph) == "fire":
		u = (LINE_SWEEP - float(bm.t) + tau) / LINE_SWEEP
	if u < 0.0 or u > 1.0:
		return INF
	return lerpf(-LINE_ARC, LINE_ARC, u) * float(bm.dir)

func _line_move(e: Dictionary, delta: float) -> void:
	var bm: Dictionary = e.bm
	bm.t = float(bm.t) - delta
	match String(bm.ph):
		"wait":   # it slides in, then waits its turn
			e.pos = Vector2(e.pos).lerp(Vector2(e.home), minf(1.0, delta * 4.5))
			if float(bm.t) <= 0.0:
				bm.ph = "lock"
				bm.t = LINE_LOCK
				bm.locked = 0.0
		"lock":   # the thin lock-on line (drawn in _sp_draw_line)
			e.pos = Vector2(e.home)
			bm.locked = float(bm.locked) + delta
			if float(bm.t) <= 0.0:
				_ways_count("sp_beams")
				if float(bm.locked) >= LINE_LOCK - 0.001:
					_ways_count("sp_beams_told")   # (the smoke check: every beam had its whole line first)
				bm.ph = "fire"
				bm.t = LINE_SWEEP + float(bm.t)
				bm.hit = false
				Sfx.play("spit", 0.45)
		"fire":
			var a: float = lerpf(-LINE_ARC, LINE_ARC, clampf(1.0 - float(bm.t) / LINE_SWEEP, 0.0, 1.0)) * float(bm.dir)
			var d: Vector2 = _line_dir(a)
			var rel: Vector2 = soldier_pos - _line_eye(e)
			if not bool(bm.hit) and rel.dot(d) > 0.0 and absf(rel.x * d.y - rel.y * d.x) < LINE_HALF:
				bm.hit = true   # a pass hits once
				var could: bool = inv_t <= 0.0
				if _hurt_pilot(GOO_DMG):
					if could:
						stat_hit_bullet += 1
					_ways_count("sp_beam_hits")
			if float(bm.t) <= 0.0:
				bm.n = int(bm.n) + 1
				bm.dir = -float(bm.dir)
				bm.ph = "out" if int(bm.n) >= LINE_ROUNDS else "rest"
				bm.t = LINE_REST
		"rest":
			if float(bm.t) <= 0.0:
				bm.ph = "lock"
				bm.t = LINE_LOCK
				bm.locked = 0.0
		"out":   # its beams spent: it lifts away
			e.pos.y -= 170.0 * delta
			if float(e.pos.y) < -70.0:
				e["sp_gone"] = true

func _sp_draw_line() -> void:
	for e in enemies:
		if String(e.get("sp", "")) != "tur" or float(e.hp) <= 0.0 or e.has("sp_gone"):
			continue
		var bm: Dictionary = e.bm
		var o: Vector2 = _line_eye(e)
		if int(bm.n) < 1:   # shielded until its first beam (_can_hurt): a thin ring of light round it, as the shielded variant's bubble
			draw_arc(Vector2(e.pos), 34.0, 0.0, TAU, 36, Color(LINE_COL.lerp(Color.WHITE, 0.5), 0.35), 1.6, true)
		if String(bm.ph) == "lock":   # the thin line where it will start, growing harder
			var k: float = clampf(1.0 - float(bm.t) / LINE_LOCK, 0.0, 1.0)
			var d0: Vector2 = _line_dir(-LINE_ARC * float(bm.dir))
			var blink: float = 1.0 if k < 0.7 else (0.6 + 0.4 * absf(sin(time_alive * 26.0)))   # it flickers just before it turns solid
			draw_line(o, o + d0 * 1200.0, Color(LINE_COL, (0.07 + 0.12 * k) * blink), 7.0, true)   # a soft glow round it, so the thin line reads on a dark sky
			draw_line(o, o + d0 * 1200.0, Color(LINE_COL.lerp(Color.WHITE, 0.25), (0.4 + 0.5 * k) * blink), 1.4 + 1.4 * k, true)
			if not _bfx_charge(o, k, LINE_COL, 54.0):
				draw_circle(o, 5.0 + 6.0 * k, Color(LINE_COL, 0.3 + 0.3 * k))
		elif String(bm.ph) == "fire":
			var a: float = lerpf(-LINE_ARC, LINE_ARC, clampf(1.0 - float(bm.t) / LINE_SWEEP, 0.0, 1.0)) * float(bm.dir)
			var d1: Vector2 = _line_dir(a)
			var fl: float = 1.0 + 0.12 * sin(time_alive * 50.0 + float(e.ph))
			if _bfx.has("deathbeam"):   # Luna s beam (the Sentinel's), tinted and thinner
				_bfx_add({"k": "beam", "pos": o, "dir": d1, "fl": fl, "col": LINE_COL.lerp(Color.WHITE, 0.15), "w": 0.62})
				continue
			draw_line(o, o + d1 * 1200.0, Color(LINE_COL, 0.22), 16.0 * fl, true)
			draw_line(o, o + d1 * 1200.0, Color(LINE_COL, 0.85), 6.5 * fl, true)
			draw_line(o, o + d1 * 1200.0, Color(1.0, 0.92, 0.94), 2.2, true)
			draw_circle(o, 11.0 * fl, Color(LINE_COL, 0.6))

# ---- what the autopilot and the test player read
# the set-piece as a threat to him at p, k decision steps (0.05 s each) from now: the ring's Scouts where they will be,
# a lane's circle about to close (as a spotter's: only at the step nearest its close), a beam where it will be
func _sp_threat(p: Vector2, k: int) -> float:
	if _sp.is_empty() or String(_sp.ph) != "go":
		return 9999.0
	var tau: float = 0.05 * float(k)
	var worst := 9999.0
	match String(_sp.k):
		"hive":
			var r: float = maxf(float(_sp.r) - RING_V * tau, RING_END)
			var rc: Vector2 = _sp.c
			for e in _sp.get("ring", []):   # (review: was every bug on the field, each through _ring_at: 72% of a decision's time, 6.7 ms on the PC)
				if float(e.hp) > 0.0 and not e.has("sp_gone"):
					worst = minf(worst, p.distance_to(rc + Vector2(e.ru) * r) - float(e.r) - RING_TOUCH + 18.0)
		"magma":
			for ln in _sp.lanes:
				if bool(ln.done):
					continue
				for c in ln.circ:
					var land_in: float = float(c.at) - float(ln.lt)
					if land_in < 0.0 or k != mini(roundi(land_in / 0.05), 14):
						continue
					worst = minf(worst, p.distance_to(Vector2(c.pos)) - SPOT_R - 6.0 + 24.0)
		"sentinel":
			for e in _sp.get("tur", []):
				if float(e.hp) <= 0.0 or e.has("sp_gone"):
					continue
				var a: float = _line_ang_at(e, tau)
				if is_inf(a):
					continue
				var o: Vector2 = _line_eye(e)
				var bx: float = o.x + tan(a) * (p.y - o.y)
				worst = minf(worst, absf(p.x - bx) * cos(a) - LINE_HALF - 10.0 + 24.0)
	return worst

# the swarm ring: where he should be heading (-1 = nowhere in particular). From late in the hush, as a player who has
# read the drifting arc: out to the gap's side at his height; once there, he holds (his own x) until the ring is past
func _sp_goal_x() -> float:
	if _sp.is_empty() or String(_sp.k) != "hive":
		return -1.0
	if String(_sp.ph) == "hush" and float(_sp.t) < SP_HUSH - 1.5:
		return -1.0
	if String(_sp.ph) == "go" and _ring_out(soldier_pos, float(_sp.r)):
		return -1.0
	if String(_sp.ph) == "go" and _ring_in_gap(soldier_pos):
		return soldier_pos.x
	return clampf(Vector2(_sp.c).x + float(_sp.side) * (RING_SAFE + 80.0), 30.0, FIELD_W - 30.0)

# ... and the height of the gap, when he is well above or below it (the ring forms round the height he flies at, kept
# between 200 and BASE_Y - 160: a hero flying lower comes up to the gap); -1 = no need
func _sp_goal_y() -> float:
	if _sp_goal_x() < 0.0 or absf(soldier_pos.y - Vector2(_sp.c).y) < 6.0:
		return -1.0
	return Vector2(_sp.c).y

# ---- the drawing
func _sp_dim() -> float:
	if _sp.is_empty():
		return _sp_fade
	var full: float = SP_DIM_LINE if String(_sp.k) == "sentinel" else SP_DIM
	var t: float = float(_sp.t)
	if String(_sp.ph) == "hush":
		return full * smoothstep(0.0, 0.7, t)
	if String(_sp.k) == "sentinel":
		return lerpf(full, full * 0.75, smoothstep(0.0, 1.0, t))   # the lights stay low while the line fires
	return full * (1.0 - smoothstep(0.0, 1.4, t))

# over the sky, under the base and everything that moves
func _sp_draw_dim() -> void:
	var a := _sp_dim()
	if a > 0.004:
		draw_rect(Rect2(Vector2(0, -_safe_top - 20.0), get_viewport_rect().size + Vector2(0, 40.0)), Color(SP_DIM_COL, a))

# on the ground, under the hero (as the target circles): the ring's gap, the lanes
func _sp_draw_ground() -> void:
	if _sp.is_empty():
		return
	var mo := UIKit.mo()
	var still: bool = mo != null and mo.reduced
	match String(_sp.k):
		"hive":
			var hush: bool = String(_sp.ph) == "hush"
			var rr: float = minf(float(_sp.r), RING_SHOW)
			var ga: float = _ring_gap_a()
			var ka: float = smoothstep(0.0, 0.8, float(_sp.t)) if hush else 1.0
			if hush:   # the ring's path, faint dots all round
				for i in 36:
					var aa: float = TAU * float(i) / 36.0
					if absf(angle_difference(aa, ga)) > RING_GAP:
						Backdrop.dot(self, _ring_at(aa, rr), 2.6, Color(RING_COL, 0.3 * ka))
			var pts := PackedVector2Array()
			for i in 17:
				pts.append(_ring_at(ga - RING_GAP + 2.0 * RING_GAP * float(i) / 16.0, rr))
			var br: float = 1.0 if still else (0.85 + 0.15 * sin(time_alive * 5.0))
			draw_polyline(pts, Color(RING_COL, 0.22 * ka), 14.0, true)   # the soft lighter arc
			draw_polyline(pts, Color(RING_COL.lerp(Color.WHITE, 0.4), 0.85 * ka * br), 3.0, true)
		"magma":
			var col: Color = SPOT_COLS[2]
			for ln in _sp.lanes:
				if bool(ln.done):
					continue
				var lt: float = float(ln.lt)
				var fa: float = smoothstep(0.0, 0.25, lt)
				var c0: Vector2 = Vector2(ln.circ[0].pos) if not ln.circ.is_empty() else Vector2(ln.a)
				draw_line(c0, Vector2(ln.b), Color(col, 0.13 * fa), 2.0, true)   # the lane
				for c in ln.circ:
					var start: float = float(c.at) - float(ln.T)
					if lt > float(c.at) + 0.05:
						continue
					if lt < start:   # waiting its turn: a faint still ring
						draw_arc(Vector2(c.pos), SPOT_R, 0.0, TAU, 32, Color(col, 0.24 * fa), 1.4, true)
					else:   # its turn: the target circle closing, as a spotter's
						_draw_spot({"pos": c.pos, "t": lt - start, "T": float(ln.T), "fam": 2, "from": c.pos, "ph": 0.0}, still)

# capture hook: CAP_CALL / styles_capture SC_WHICH=sp_hive (or sp_magma, sp_sentinel): the set-piece of that kind starts
# now, the sky cleared (the hero in the middle, low)
func _dbg_setpiece(kind: String) -> void:
	wave_spawn_t = 99.0
	enemies.clear()
	enemy_bullets.clear()
	_spots.clear()
	_strikes.clear()
	_sp_reset()
	soldier_pos = Vector2(150.0, BASE_Y - 200.0)
	_sp_start(kind)
	_sp.side = 1.0
