class_name FM
extends RefCounted
# THE FIRST MINUTES (DESIGN-DECISIONS.md 0.10 rows 10.a / 10.b, SETTLED-2026-12-10.md, Rudy's notes 9 and 26):
# "I can fight. I can build. My base fights with me."
#   stage 1 = the hero only (no building, the core asleep, no core tap);
#   its win leads Home, where a one-time walk (guide_walk.gd, walk "base1") takes the player to the Base page;
#   he CHOOSES his first building (one of TRIO, free); the two not chosen open again after stage 5 and after stage 8
#   for 800 and 1,500 coins (Base.from_of / cost_of);
#   his next fight teaches the core tap the first time bugs are in its reach (battle.gd "THE FIRST-MINUTES LESSON"),
#   and from then on the core is lit in every fight.
# THE RULES OF WHO SEES IT live here, so every script asks the same question:
#   save "fm"       1 = a save born on this build (the new first minutes), 0 = an older save. Written by touch()
#                   the first time a save meets Home or a fight. An older save (any stage won, any building owned,
#                   the old lesson taken) is never walked, keeps the Shield Generator it had by default, keeps every
#                   building it owns, and its core is always lit (H of the brief: nothing changes for it).
#   save "fm_pick"  the first building this save chose ("" / absent = not chosen yet).
#   save "core_taught" (the old key of the core-tap lesson) = the lesson is done: the core is lit.
# A save with no "fm" key yet (a tool's hand-made save, the very first frame of a new one) is judged by fresh().

const KEY := "fm"
const PICK := "fm_pick"
const WALK := "base1"
const TRIO := ["shield_gen", "repair_bay", "armory"]   # in Base.ORDER order (the lock-back rule reads this one)
const SHOW := ["shield_gen", "armory", "repair_bay"]   # the order the three cards STAND in (10.l, as settled; only the look)
const FORCE := "fm_force"         # root meta: the Base page is to open with the choice of three up (lead)
const BACK_STAGE := [5, 8]        # the two not chosen open after these stages, in Base.ORDER order ...
const BACK_COST := [800, 1500]    # ... for these coins (the prices of the second and third building before 10 Dec)
const OPEN_AFTER := 1             # the Base page opens once this stage is cleared (an older save: Unlocks' own stage)
# the three cards' one line (SETTLED-2026-12-10.md: no numbers)
const LINE := {"shield_gen": "Protects your base", "armory": "Your hero hits harder", "repair_bay": "Mends your base after every wave"}

# nothing played yet: stage 1 not won, no building owned, neither lesson taken
static func fresh(save: Dictionary) -> bool:
	if int(save.get("stage_unlocked", 1)) > 1:
		return false
	if bool(save.get("core_taught", false)) or bool(save.get("ability_taught", false)):
		return false
	var b = save.get("base", null)
	if typeof(b) == TYPE_DICTIONARY:
		var lv = (b as Dictionary).get("levels", {})
		if typeof(lv) == TYPE_DICTIONARY and not (lv as Dictionary).is_empty():
			return false
	return true

# a save of the new first minutes?
static func is_new(save: Dictionary) -> bool:
	if save.has(KEY):
		return int(save[KEY]) == 1
	return fresh(save)

# the first meeting of a save with this build: it is marked for good. True when the save changed.
static func touch(save: Dictionary) -> bool:
	if save.has(KEY):
		return false
	save[KEY] = 1 if fresh(save) else 0
	return true

static func picked(save: Dictionary) -> String:
	return String(save.get(PICK, ""))

static func owns_any(save: Dictionary) -> bool:
	return not Dictionary(Base.read(save).levels).is_empty()

# the first building is still to be chosen: the empty pad opens the choice of three (base_tab.gd first_build)
static func choosing(save: Dictionary) -> bool:
	return is_new(save) and picked(save) == "" and not owns_any(save) and int(save.get("stage_unlocked", 1)) > OPEN_AFTER and not DevTools.on

# EVERY NEW PLAYER ENDS UP WITH A FIRST BUILDING (DESIGN-DECISIONS 10.l, Rudy 10 Dec: "Yes, always build").
# A new save that has won stage 1 and owns no building cannot start a fight: whatever would start one (Home's FIGHT,
# the Campaign map, a mode, Today's Mission, an Expedition, "Next stage" / "Play again" on an end card, "Continue" on
# the crash question) takes him to the Base page with the choice of three already up instead (lead). It does not
# matter how he got here: SKIP on the walk (the walk's "pick" step is a "must", guide_walk.gd), a walk skipped under
# the rule before 10.l, a FIGHT tapped past the walk. The building stays free; Store, Heroes and Quests stay open.
# Once a building stands this is never true again. An older save (fm = 0) and dev mode: never.
static func must_build(save: Dictionary) -> bool:
	return choosing(save)

# THE ONE DOOR: every way into a fight asks this before it charges or writes anything (Energy.try_play does it for
# all that pay Fuel; hub.gd's crash question and run_map.gd's stops ask it themselves). True = no fight now, he is
# on his way to the choice. `from` = any node of the page asking (null or outside the tree, a tool: never gated).
static func gate(from: Node) -> bool:
	if from == null or not is_instance_valid(from) or not from.is_inside_tree():
		return false
	if not must_build(Progress.read()):
		return false
	lead(from)
	return true

# to the Base page, the choice of three open (hub.gd _fm_force_tick opens it once the page stands)
static func lead(from: Node) -> void:
	var root := from.get_tree().root
	root.set_meta("gear_page", 1)
	root.set_meta(FORCE, true)
	UIKit.to_tab(from, "NavGear")

# the two of TRIO not chosen, in Base.ORDER order ([] = nothing chosen yet)
static func others(save: Dictionary) -> Array:
	var p := picked(save)
	var out: Array = []
	if p == "":
		return out
	for id in TRIO:
		if String(id) != p:
			out.append(String(id))
	return out

# THE WALK (once a save): due from the first win until it is finished or skipped
static func walk_due(save: Dictionary) -> bool:
	return is_new(save) and not DevTools.on and int(save.get("stage_unlocked", 1)) > OPEN_AFTER and not GuideWalk.finished(save, WALK)

# the win card of stage 1 names the detour ("Your base awaits"): this save has just won its first fight
static func win_detour(save: Dictionary, stage: int) -> bool:
	return stage == 1 and is_new(save) and not DevTools.on and not owns_any(save) and not GuideWalk.finished(save, WALK)

# THE CORE IN A FIGHT: 1.0 = asleep (no building yet: Luna's base dimmed, pads bare, no arc), 0.0 = the base stands
static func sleep_of(save: Dictionary) -> float:
	return 1.0 if is_new(save) and not bool(save.get("core_taught", false)) and not owns_any(save) and not DevTools.on else 0.0

# the core's own light is out and the core tap is off: until the lesson's tap
static func core_dark(save: Dictionary) -> bool:
	return is_new(save) and not bool(save.get("core_taught", false)) and not DevTools.on

# the lesson can run in this fight: the core is dark and a building stands on the base
static func lesson_due(save: Dictionary) -> bool:
	return core_dark(save) and not Array(Base.stats(save).on).is_empty()
