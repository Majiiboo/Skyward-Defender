extends SceneTree
# AIM FOR THIS (DECISION 10.i, REVIEW-q_aim.md): a DRAW simulation. No fight is played: only the picks of a fight are
# dealt, with the game's own draw (Cards.draw) and the same three rules battle.gd _offer lays over it (the partner of
# a main card at its level dealt into the last slot, a ready evolution in the middle slot, a ready bond in the
# first), and a test player takes one card of each three, scored as tools/balance_sim.gd scores them (health needs
# left out: nobody is hurt here).
#
#   godot --headless --path . --script res://tools/dev/aim_sim.gd
#   AIM_RUNS    fights per cell (2000)          AIM_HEROES  "rook,sparks,frost"
#   AIM_W       the weight to measure (Cards.AIM_W, 1.6)          AIM_SEED  (7)
#
# A cell = one hero, one stage (10, 20, 50: his level, his base and the number of picks of a fight there, read off
# tools/balance_sim.gd SIM_KIT=auto on 10 Dec), one aimed evolution (his signature, and the newest shared one open at
# that level). Four arms a cell:
#   none        no aim marked: how often THAT evolution is completed anyway
#   mark        the aim marked (weight x AIM_W), the player picks as before
#   follow x1   no weight, but the player takes an aimed card whenever one is offered (what the mark would do if it
#               only told the player what to take)
#   mark+follow the aim marked AND the player takes its cards: what a player who uses the feature gets
# For each: the share of fights in which the aimed evolution was taken by the last pick, the evolutions taken a
# fight, and the share of fights that end with NO evolution at all, with why.
# It writes no save.

const STAGES := [
	{"stage": 10, "lv": 10, "picks": 13, "base": ["shield_gen", "repair_bay"], "talents": 0, "shared": "railstorm"},
	{"stage": 20, "lv": 17, "picks": 18, "base": ["shield_gen", "repair_bay", "armory"], "talents": 3, "shared": "thunder_lance"},
	{"stage": 50, "lv": 34, "picks": 18, "base": ["shield_gen", "repair_bay", "armory", "medbay"], "talents": 12, "shared": "guardian_wing"},
]
const CARD_VALUE := {
	"heavy_bolts": 9.0, "burst_fire": 9.0, "rapid_pulse": 8.5, "split_shot": 7.5, "full_magazine": 7.5, "arc_tether": 6.0, "target_lock": 5.5, "guard_wing": 5.0, "reflective_barrier": 4.0, "spiked_hull": 3.0, "coolant_vent": 4.0, "field_repairs": 3.5, "low_orbit_care": 3.0, "focus_fire": 7.0,
	"piercing_rounds": 7.0, "chain_spark": 6.5, "killer_instinct": 5.5, "radar_sweep": 5.5, "seeker": 5.5, "frost_rounds": 5.0,
	"drone_barrage": 4.5, "drone_uplink": 4.0, "magnet": 4.0, "nova_burst": 4.0, "reactor_surge": 3.5, "core_overload": 3.0, "mirror_shell": 3.0,
	"aegis": 3.5, "shield_recharge": 3.5, "field_medic": 3.0, "reinforced_hull": 3.0, "shield_surge": 3.0, "stim_pack": 3.0, "second_wind": 3.0,
	"nanobots": 2.5, "plate_up": 2.5, "rich_seam": 1.0, "salvage": 1.0,
}
const HERO_CARD_VALUE := 9.0
const EVO_ORDER := ["storm_volley", "railstorm", "thunder_lance", "flak_wall", "gem_barrage", "guardian_wing", "cluster_storm", "afterburner", "prism_shot"]
const EARLY_PICKS := 4
const FOLLOW_BONUS := 6.0

var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	var runs := int(OS.get_environment("AIM_RUNS")) if OS.get_environment("AIM_RUNS") != "" else 2000
	var heroes: Array = Array((OS.get_environment("AIM_HEROES") if OS.get_environment("AIM_HEROES") != "" else "rook,sparks,frost").split(",", false))
	var w := float(OS.get_environment("AIM_W")) if OS.get_environment("AIM_W") != "" else Cards.AIM_W
	rng.seed = int(OS.get_environment("AIM_SEED")) if OS.get_environment("AIM_SEED") != "" else 7
	print("AIM SIM  %d fights a cell, weight x%.2f, heroes %s" % [runs, w, ",".join(heroes)])
	print("hero    stage  aim             arm          aim taken  evolutions/fight  no evolution  (why none: no main card at its level / main card ready but its partner not taken / other)")
	var tot := {}   # arm -> [aim taken, fights, none]
	for st in STAGES:
		for h in heroes:
			var hero := String(h)
			for aim in ["sig_" + hero, String(st.shared)]:
				for arm in ["none", "mark", "follow x1", "mark+follow"]:
					Cards.AIM_W = w if arm.begins_with("mark") else 1.0
					var res := _cell(hero, st, aim, arm != "none", arm.ends_with("follow") or arm == "follow x1", runs)
					print("%-7s %5d  %-15s %-12s %8.1f%%  %16.2f  %11.1f%%  (%.1f%% / %.1f%% / %.1f%%)" % [hero, int(st.stage), aim, arm,
						100.0 * res.got / runs, float(res.evos) / runs, 100.0 * res.none / runs, 100.0 * res.why_main / runs, 100.0 * res.why_partner / runs, 100.0 * res.why_other / runs])
					var key := "%d %s" % [int(st.stage), arm]
					var t: Array = tot.get(key, [0, 0, 0, 0])
					t[0] += int(res.got); t[1] += runs; t[2] += int(res.none); t[3] += int(res.evos)
					tot[key] = t
	print("\nALL HEROES AND AIMS TOGETHER")
	print("stage  arm          aim taken  evolutions/fight  no evolution")
	for st in STAGES:
		for arm in ["none", "mark", "follow x1", "mark+follow"]:
			var t: Array = tot["%d %s" % [int(st.stage), arm]]
			print("%5d  %-12s %8.1f%%  %16.2f  %11.1f%%" % [int(st.stage), arm, 100.0 * t[0] / t[1], float(t[3]) / t[1], 100.0 * t[2] / t[1]])
	quit(0)

# `mark`: the aim is passed to the draw (its weight is Cards.AIM_W, set by the caller); `follow`: the player takes its cards
func _cell(hero: String, st: Dictionary, aim: String, mark: bool, follow: bool, runs: int) -> Dictionary:
	var out := {"got": 0, "evos": 0, "none": 0, "why_main": 0, "why_partner": 0, "why_other": 0}
	var fielded: Array = (st.base as Array).duplicate()
	fielded.append("*drone")
	fielded.append("*pulse")
	var lv := int(st.lv)
	for i in runs:
		var levels := {}
		var taken := 0
		var evos := 0
		for p in int(st.picks):
			var offer := _offer(levels, p + 2, fielded, hero, int(st.talents), lv, aim if mark else "")
			if offer.is_empty():
				break
			var best := _choose(offer, levels, hero, lv, aim if follow else "", taken)
			levels[best] = int(levels.get(best, 0)) + 1
			taken += 1
			if Cards.FUSIONS.has(best):
				evos += 1
		out.evos += evos
		if levels.has(aim):
			out.got += 1
		if evos == 0:
			out.none += 1
			var any_main := false
			var stuck := false
			for f in Cards.evos_open(hero, lv, levels, true):
				var mn := String(Cards.FUSIONS[f].parts[0])
				if Cards.CARDS.has(mn) and int(levels.get(mn, 0)) >= Cards.evo_level(mn):
					any_main = true
					if int(levels.get(String(Cards.FUSIONS[f].parts[1]), 0)) == 0:
						stuck = true
			if not any_main:
				out.why_main += 1
			elif stuck:
				out.why_partner += 1
			else:
				out.why_other += 1
	return out

# battle.gd _offer, without the fight
func _offer(levels: Dictionary, run_level: int, fielded: Array, hero: String, talents: int, lv: int, aim: String) -> Array:
	var picks := Cards.draw(levels, 3, rng, run_level, false, fielded, hero, talents, lv, aim)
	for f in Cards.evos_open(hero, lv, levels, true):
		var mn := String(Cards.FUSIONS[f].parts[0])
		var pt := String(Cards.FUSIONS[f].parts[1])
		if not Cards.CARDS.has(mn) or not Cards.CARDS.has(pt) or Cards.CARDS[pt].has("building"):
			continue
		if Cards.CARDS[pt].has("hero") and String(Cards.CARDS[pt].hero) != hero:
			continue
		if int(levels.get(mn, 0)) >= Cards.evo_level(mn) and int(levels.get(pt, 0)) == 0 and Cards.open_for(pt, hero, lv) and not picks.has(pt):
			if picks.size() >= 3:
				picks[2] = pt
			else:
				picks.append(pt)
			break
	var ready := Cards.evos_ready(hero, lv, levels, true)
	var bonds := Cards.bonds_open(levels, fielded)
	if not ready.is_empty():
		if picks.size() >= 3:
			picks[1] = ready[0]
		else:
			picks.append(ready[0])
	if not bonds.is_empty() and not picks.has(bonds[0]):
		if picks.size() >= 3:
			picks[0] = bonds[0]
		else:
			picks.append(bonds[0])
	return picks

# tools/balance_sim.gd _pick / _card_score / _evo_score, with nobody hurt
func _choose(offer: Array, levels: Dictionary, hero: String, lv: int, follow_aim: String, taken: int) -> String:
	var evo := false
	for id in offer:
		if Cards.is_evo(String(id)):
			evo = true
	var best := String(offer[0])
	var top := -1e9
	for id in offer:
		var sid := String(id)
		var s := -1.0
		if Cards.FUSIONS.has(sid):
			s = 10.0 if sid.begins_with("sig_") else 8.0 - float(maxi(EVO_ORDER.find(sid), 0))
			var off := String(Cards.FUSIONS[sid].parts[0])
			if int(levels.get(off, 0)) > 0:
				s += 2.0 + 0.5 * int(levels.get(off, 0))
		elif not evo and Cards.CARDS.has(sid):
			s = _score(sid, levels, hero, lv, follow_aim, taken)
		if s > top:
			top = s
			best = sid
	return best

func _score(id: String, levels: Dictionary, hero: String, hero_lv: int, follow_aim: String, taken: int) -> float:
	var lv := int(levels.get(id, 0))
	var v := HERO_CARD_VALUE if id == Cards.hero_card(hero) else float(CARD_VALUE.get(id, 3.0))
	if Cards.type_of(id) != "def" and v >= 5.0 and taken < EARLY_PICKS:
		v += 2.0
	v -= 0.6 * lv
	if int(Cards.CARDS[id].max) >= 5 and lv == int(Cards.CARDS[id].max) - 1:
		v += 2.0
	var ev := Cards.evolves_to(id)
	if ev != "" and Cards.unlock_level(ev) <= hero_lv and not levels.has(ev):
		v += 1.0 + 1.2 * lv
	if Cards.partner_for(id, levels) != "" and lv == 0:
		v += 2.5
	if follow_aim != "" and Cards.aim_needs(id, follow_aim, levels) and Cards.within_reach(follow_aim, hero, hero_lv):
		v += FOLLOW_BONUS
	return v
