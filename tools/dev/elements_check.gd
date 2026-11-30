extends "res://tools/balance_sim.gd"
# DOES EACH ELEMENT'S STATUS REALLY LAND? (REVIEW-elements.md) The ordinary fight simulator, cut short,
# that watches the bugs while one hero fires one weapon and prints which statuses it ever saw on them:
#   slow / freeze / burn / mark / ramp (the energy beam building up, Orbit s focus) / drain (void) / coat (ink) /
#   ghost (ghost-flame) / blind, and on the hero's side: heal (health coming back) and arcs (lightning).
# So the cards do not muddy it, the test player here only takes cards that put no status on a bug
# (NEUTRAL) and passes every evolution; a card it had to take anyway is listed after "other:".
# The ability and the Core Pulse are held back, and Ember s starting Afterburn is switched off, so only
# the WEAPON is under test. A hero who starts with his hero card (the Epic ones) shows it under "cards".
# Run (override.cfg with a folder whose name contains "sim", as for balance_sim):
#   SIM_STAGES=12 SIM_RUNS=1 SIM_PILOT=human SIM_KIT=auto SIM_BASE=none SIM_EVO_MAX=0 \
#   SIM_HERO=frost SIM_WEAPON=main SIM_WLV=30 godot --headless --path . --script res://tools/dev/elements_check.gd
#   EL_SECONDS = how many seconds of the fight to watch (45)
# One line a run:  STATUS hero class wlv | slow 12% freeze 0% ... | heal n arcs n | cards ... | other: ...
# (a percentage = the share of watched moments in which at least one bug on the field carried it)

const NEUTRAL := ["heavy_bolts", "rapid_pulse", "magnet", "reinforced_hull", "shield_recharge", "hair_trigger", "heavy_caliber",
	"killer_instinct", "burst_fire", "split_shot", "piercing_rounds", "seeker", "overdrive", "ricochet", "second_wind", "quick_study"]
const KEYS := ["slow", "freeze", "burn", "mark", "ramp", "drain", "coat", "ghost", "blind"]

var _seen := {}
var _ticks := 0
var _heal := 0
var _arcs := 0
var _other: Array = []
var _limit := 45.0

func _initialize() -> void:
	if OS.get_environment("EL_SECONDS") != "":
		_limit = float(OS.get_environment("EL_SECONDS"))
	super._initialize()

func _pick() -> void:
	var offer: Array = b._offer()
	for id in offer:
		if Cards.is_evo(id):
			super._pick()   # (SIM_EVO_MAX=0: balance_sim passes it over)
			return
	var best := ""
	for id in offer:
		if NEUTRAL.has(String(id)):
			best = String(id)
			break
	if best == "":
		best = String(offer[0])
		_other.append(best)
	r.cards.append(best)
	b._pick_card(best)

func _step() -> bool:
	if steps == 0:
		_seen = {}
		for k in KEYS:
			_seen[k] = 0
		_ticks = 0
		_heal = 0
		_arcs = 0
		_other = []
	b._ult_t = 99.0     # no ability and no Core Pulse: only the weapon is under test
	b._pulse_t = 99.0
	if steps == 0:
		b._burn_level = 0   # (an Epic hero starts with his hero card: Ember s would set everything alight)
	var hp0: float = b.pilot_hp
	var z0: int = b.zaps.size()
	var ok: bool = super._step()
	if b.pilot_hp > hp0 + 0.00001:
		_heal += 1
	if b.zaps.size() > z0:
		_arcs += b.zaps.size() - z0
	var now := {}
	for e in b.enemies:
		if float(e.get("slow_t", 0.0)) > 0.0: now["slow"] = true
		if float(e.get("freeze_t", 0.0)) > 0.0: now["freeze"] = true
		if float(e.get("burn_t", 0.0)) > 0.0: now["burn"] = true
		if float(e.get("mark_t", 0.0)) > 0.0: now["mark"] = true
		if int(e.get("ramp", 0)) > 1 and b.time_alive - float(e.get("ramp_at", -9.0)) < 0.6: now["ramp"] = true
		if b.time_alive - float(e.get("drain_at", -9.0)) < 0.3: now["drain"] = true
		if float(e.get("coat_until", 0.0)) > b.time_alive: now["coat"] = true
		if float(e.get("ghost_t", 0.0)) > 0.0: now["ghost"] = true
		if float(e.get("blind_until", 0.0)) > b.time_alive: now["blind"] = true
	if not b.enemies.is_empty():
		_ticks += 1
		for k in now:
			_seen[k] = int(_seen[k]) + 1
	if b.time_alive > _limit:
		return false
	return ok

func _finish() -> void:
	var bits: Array = []
	for k in KEYS:
		bits.append("%s %d%%" % [k, roundi(100.0 * float(_seen[k]) / maxf(float(_ticks), 1.0))])
	print("STATUS %s %s wlv %s | %s | heal %d arcs %d | cards %s | other: %s" % [b._hero_id, OS.get_environment("SIM_WEAPON"), OS.get_environment("SIM_WLV"),
		"  ".join(bits), _heal, _arcs, ",".join(b.card_levels.keys()), ",".join(_other)])
	super._finish()
