class_name Perf
extends RefCounted
# Performance modes (Rudy, dev159, queue 27): how hard the game drives the phone.
#   saver     the fight at 30, the engine rests between frames, lighter menu effects (fewer stars and motes,
#             still wallpaper, no ambient loops, no button sheen, a flat bottom bar), fewer battle shards
#   balanced  the fight at 60 (the default)
#   full      no cap in the fight: 90 / 120 on phones with those screens (v-sync still on)
# Save: "perf": mode id. Applied at start (title, hub) and when changed (Settings page).
# show_fps (save "show_fps"): a small frame counter in battle and on the Settings page.
#
# THE MENUS (MOTION-STANDARD.md section 3.8, phase 1): the frame rate outside a running fight belongs to Motion
# (motion.gd, which took over perf_idle.gd): the panel's full rate while anything moves or a finger is down,
# nothing drawn once everything is still, in every mode ("Balanced" now means: menus at full speed while
# moving). The modes' caps below are the FIGHT's. A cap must divide the panel's refresh rate, or frames come
# unevenly (a 60 cap on a 90 Hz panel shows frames for 1, 2, 1, 2 refreshes): fight_cap() picks the divisor
# of the panel rate at or above the mode's number.
# RESTING: `resting` is set by Motion while its safety net holds an unattended screen to REST_FPS.

const MODES := ["saver", "balanced", "full"]
const INFO := {
	"saver":    {"name": "Battery saver", "desc": "30 fps, lighter effects, longest battery", "fps": 30},
	"balanced": {"name": "Balanced",      "desc": "60 fps, every effect on",               "fps": 60},
	"full":     {"name": "Full throttle", "desc": "No cap: 90 / 120 on fast screens",      "fps": 0},
}
const REST_FPS := 30           # Motion's safety cap for a screen left alone that still redraws (see motion.gd)
static var mode := "balanced"
static var show_fps := false
static var resting := false    # set by Motion only

static func read(save: Dictionary) -> String:
	var m := String(save.get("perf", "balanced"))
	return m if INFO.has(m) else "balanced"

static func apply_from(save: Dictionary) -> void:
	show_fps = bool(save.get("show_fps", false))
	apply(read(save))

# the frame cap a mode asks for in a fight (0 = none); rest = the old resting cap on top
static func cap(m: String, rest: bool) -> int:
	var fps := int(INFO[m if INFO.has(m) else "balanced"].fps)
	if rest and (fps == 0 or fps > REST_FPS):
		return REST_FPS
	return fps

# the fight's cap on a panel of `panel_hz` (0 = unknown): the mode's number, moved UP to the nearest whole divisor
# of the panel rate so every frame stays on screen for the same number of refreshes, and the fight is never
# slower than the mode says. 60 on a 60 or 120 Hz panel stays 60; on a 90 Hz panel it becomes 90 (not 45),
# on 144 Hz 72; 30 stays 30 on 60 / 90 / 120. (Phase 7: once Native can ask the panel for the cap's own rate,
# "Balanced: panel 60, cap 60", the even-divisor rule of section 3.8 can take over.) Motion reads the panel
# rate once when a fight starts, not every frame.
static func fight_cap(m: String, panel_hz: float) -> int:
	var fps := cap(m, false)
	var hz := roundi(panel_hz)
	if fps <= 0 or hz <= 0 or fps >= hz or hz % fps == 0:
		return fps
	for d in range(hz / fps, 0, -1):   # the largest d with hz / d >= fps: the smallest divisor not below fps
		if hz % d == 0 and hz / d >= fps:
			return hz / d
	return hz

static func apply(m: String) -> void:
	mode = m if INFO.has(m) else "balanced"
	var mo := _motion()
	if mo != null:
		mo.call("apply_policy")   # (Motion decides: menus or fight)
	else:
		Engine.max_fps = cap(mode, resting)
		OS.low_processor_usage_mode = mode == "saver"

static func _motion() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("Motion")

# kept for old callers: Motion owns the rest now
static func set_resting(on: bool) -> void:
	resting = on

# lighter visuals on (battery saver)
static func lite() -> bool:
	return mode == "saver"

static func set_mode(save: Dictionary, m: String) -> void:
	save["perf"] = m
	apply(m)
