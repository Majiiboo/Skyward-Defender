class_name Perf
extends RefCounted
# Performance modes (Rudy, dev159, queue 27): how hard the game drives the phone.
#   saver     30 fps cap, the engine rests between frames, lighter menu effects (fewer
#             stars and motes, still wallpaper, no button sheen, a flat bottom bar), fewer battle shards
#   balanced  60 fps cap (the default)
#   full      no cap: 90 / 120 on phones with those screens (v-sync still on)
# Save: "perf": mode id. Applied at start (hub) and when changed (Settings page).
# show_fps (save "show_fps"): a small frame counter in battle and on the Settings page.
#
# RESTING (store build, 2026-11-28; the phone ran hot): the frame cap is engine-wide, so it holds in every
# scene. On top of it perf_idle.gd (autoload PerfIdle) sets `resting` when nobody has touched the screen
# for a few seconds outside a running fight; the cap then drops to REST_FPS until the next touch. A menu
# left open, Home with its far-off battle, a pause menu or an end screen then costs the phone half the work.

const MODES := ["saver", "balanced", "full"]
const INFO := {
	"saver":    {"name": "Battery saver", "desc": "30 fps, lighter effects, longest battery", "fps": 30},
	"balanced": {"name": "Balanced",      "desc": "60 fps, every effect on",               "fps": 60},
	"full":     {"name": "Full throttle", "desc": "No cap: 90 / 120 on fast screens",      "fps": 0},
}
const REST_FPS := 30           # the cap while nobody touches a screen that is not a running fight
static var mode := "balanced"
static var show_fps := false
static var resting := false    # set by PerfIdle only

static func read(save: Dictionary) -> String:
	var m := String(save.get("perf", "balanced"))
	return m if INFO.has(m) else "balanced"

static func apply_from(save: Dictionary) -> void:
	show_fps = bool(save.get("show_fps", false))
	apply(read(save))

# the frame cap a mode asks for right now (0 = none)
static func cap(m: String, rest: bool) -> int:
	var fps := int(INFO[m if INFO.has(m) else "balanced"].fps)
	if rest and (fps == 0 or fps > REST_FPS):
		return REST_FPS
	return fps

static func apply(m: String) -> void:
	mode = m if INFO.has(m) else "balanced"
	Engine.max_fps = cap(mode, resting)
	OS.low_processor_usage_mode = mode == "saver"

static func set_resting(on: bool) -> void:
	if resting == on:
		return
	resting = on
	Engine.max_fps = cap(mode, resting)

# lighter visuals on (battery saver)
static func lite() -> bool:
	return mode == "saver"

static func set_mode(save: Dictionary, m: String) -> void:
	save["perf"] = m
	apply(m)
