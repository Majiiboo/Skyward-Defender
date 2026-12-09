class_name Sfx
extends RefCounted
# Sound effects. No sound pack exists, so every sound is SYNTHESIZED in code: a short wave
# built from a few layers, cached as an AudioStreamWAV and played from a small pool of
# AudioStreamPlayers under the scene root. Drop a real file at res://sfx/<name>.ogg or .wav
# and it is used instead of the synth, so DEFS below is also the shopping list for a sound pack.
# Save "sound_on" / "sfx_vol" / "haptics" (Settings): apply_from(save) at start.
#
# THE SOUND PASS (2026-11-30; written by analysis, NOBODY HAS HEARD IT: see REVIEW-sound.md
# and tools/dev/sfx_probe.gd, which measures every sound):
#   - every sound has a ROLE, and the role sets how loud it is (ROLE_DB): the things that fire
#     many times a second (shots, hits) sit far under a button s confirmation, and the rare big
#     moments sit on top. Loudness is measured on what a PHONE SPEAKER can play (lows under
#     about 300 Hz are weighted away), so a deep thump is not "loud" on paper and silent in the hand.
#   - every sound is cleaned when built: slow drift (DC) filtered out, a 3 ms fade in and a
#     6 ms fade out (no clicks), a ceiling at CEIL (nothing clips), and a limiter on the Master
#     bus for the moments when many play at once.
#   - "vary": a small random pitch on every play, so a repeated sound is never a machine gun.
#   - "duck": the music dips under a big moment; "hush": it stays low (the result screen)
#     until the next wave or track.  "buzz": a short tick of vibration with the sound.
#   - the pool never lets a small sound cut off a big one.
#   - sounds are built once, on a helper thread, so the first shot of a fight does not stutter.

const RATE := 22050
const POOL := 14
const CEIL := 0.71           # no sample of a built sound goes above this (-3 dB)
const FADE_IN := 0.003
const FADE_OUT := 0.006
static var enabled := true
static var haptics := true   # Settings > Vibration (save "haptics")
static var volume := 1.0     # Settings > Volume (save "sfx_vol"): 0.3 quiet, 0.6 medium, 1.0 full
static var _cache := {}      # name -> AudioStream (guarded by _lock: the helper thread fills it)
static var _lock: Mutex = Mutex.new()
static var _players: Array = []
static var _prio: Array = []   # per player: the rank of the sound it carries
static var _pool: Node = null
static var _last := {}       # name -> msec of its last play (per-sound throttle)
static var _streak := {}     # name -> [count, msec] for rising pitch on quick repeats (gems)

# role -> [loudness in dB (the loudest 50 ms, phone-weighted), rank (higher = never cut off by lower), default vary]
const ROLE_DB := {
	"hit":    [-27.0, 0, 0.06],   # a bolt landing: many a second
	"shot":   [-25.0, 0, 0.04],   # the hero s own gun: many a second
	"pickup": [-23.0, 1, 0.0],    # gems and coins (they rise in pitch by themselves)
	"tick":   [-21.0, 1, 0.05],   # a finger on a button
	"kill":   [-21.0, 1, 0.08],   # a bug going down
	"enemy":  [-20.0, 2, 0.04],   # a bug or a hazard winding up: a warning to hear
	"heavy":  [-17.0, 2, 0.03],   # the launcher, a blast, a hit on a boss
	"ui":     [-15.0, 3, 0.0],    # a confirmation: bought, claimed, upgraded, a card
	"alert":  [-13.0, 3, 0.0],    # the HERO is hurt
	"base":   [-13.0, 3, 0.0],    # the BASE is hurt (c1base, COMBAT-PLAN Pass 1: its own role, so the base's voice is told from the hero's and tuned apart)
	"big":    [-10.5, 4, 0.0],    # rare moments: a boss, a win, an ascend
}

# layers: wave sine|tri|square|saw|noise, f (Hz) gliding to f2 over t seconds, vol 0-1,
#   a attack (s), delay (s), bend (>1 = the pitch moves fast at first, <1 = late),
#   dec (how fast it dies away: 2 normal, 3 short and percussive, 1 slow),
#   lp (0-1 low-pass: small = dull, 1 = open; noise defaults 0.4, square / saw 0.5), lp2 (it glides there),
#   hp (true: only the top of the noise: a tick or a hiss), h2 / h3 (overtones on a sine or tri: a bell),
#   vib + vibd (a waver in pitch, Hz and share), trem (a flutter in loudness, Hz).
# per sound: role, trim (dB on top of the role), gap (least ms between two plays), vary, duck (dB),
#   hush (dB), unhush, buzz (ms).
const DEFS := {
	# ---------------------------------------------------------------- touch
	"tap": {"role": "tick", "gap": 40, "layers": [
		{"wave": "sine", "f": 1150, "f2": 780, "t": 0.032, "dec": 3.0, "vol": 0.5},
		{"wave": "noise", "hp": true, "t": 0.008, "a": 0.0, "vol": 0.22}]},
	"locked": {"role": "ui", "trim": -2.0, "gap": 150, "layers": [   # "no": a low short double
		{"wave": "tri", "f": 233, "f2": 196, "t": 0.09, "dec": 1.5, "vol": 0.5},
		{"wave": "square", "f": 466, "f2": 392, "t": 0.07, "lp": 0.2, "dec": 1.5, "vol": 0.16},
		{"wave": "tri", "f": 185, "f2": 165, "t": 0.12, "dec": 1.5, "vol": 0.5, "delay": 0.13},
		{"wave": "square", "f": 370, "f2": 330, "t": 0.09, "lp": 0.2, "dec": 1.5, "vol": 0.16, "delay": 0.13}]},
	# ---------------------------------------------------------------- the hero s guns (Shots.FEEL)
	"shot_pellet": {"role": "shot", "gap": 55, "layers": [   # a crisp "pew": a fast fall in pitch + a tick
		{"wave": "square", "f": 1500, "f2": 380, "bend": 3.0, "t": 0.05, "a": 0.001, "vol": 0.45},
		{"wave": "sine", "f": 2600, "f2": 1200, "t": 0.02, "a": 0.0, "vol": 0.2},
		{"wave": "noise", "hp": true, "t": 0.012, "a": 0.0, "vol": 0.3}]},
	"shot_ball": {"role": "shot", "gap": 55, "layers": [     # a soft "pof"
		{"wave": "sine", "f": 430, "f2": 150, "bend": 2.5, "t": 0.09, "a": 0.002, "h2": 0.3, "vol": 0.6},
		{"wave": "tri", "f": 860, "f2": 300, "bend": 2.5, "t": 0.05, "a": 0.002, "vol": 0.2},
		{"wave": "noise", "lp": 0.25, "t": 0.05, "a": 0.003, "vol": 0.3}]},
	"stream": {"role": "shot", "trim": -2.0, "gap": 95, "layers": [   # a hiss that overlaps itself into a spray
		{"wave": "noise", "lp": 0.7, "t": 0.15, "a": 0.03, "dec": 1.2, "vol": 0.4},
		{"wave": "sine", "f": 1700, "f2": 1400, "t": 0.13, "a": 0.03, "vib": 30.0, "vibd": 0.03, "vol": 0.1}]},
	"shot_charge": {"role": "heavy", "trim": -2.0, "gap": 80, "layers": [   # a rise, then the release
		{"wave": "sine", "f": 500, "f2": 1600, "bend": 0.6, "t": 0.1, "a": 0.004, "vol": 0.5},
		{"wave": "square", "f": 1000, "f2": 300, "bend": 3.0, "t": 0.08, "a": 0.001, "vol": 0.3, "delay": 0.02},
		{"wave": "noise", "hp": true, "t": 0.02, "a": 0.0, "vol": 0.2, "delay": 0.02}]},
	"shot_heavy": {"role": "heavy", "gap": 120, "layers": [   # a thump with a body a phone can play
		{"wave": "sine", "f": 170, "f2": 45, "bend": 3.0, "t": 0.26, "a": 0.003, "vol": 0.9},
		{"wave": "tri", "f": 480, "f2": 140, "bend": 3.0, "t": 0.14, "a": 0.002, "vol": 0.5},
		{"wave": "noise", "lp": 0.3, "t": 0.13, "a": 0.002, "vol": 0.5},
		{"wave": "noise", "hp": true, "t": 0.015, "a": 0.0, "vol": 0.3}]},
	"boom": {"role": "heavy", "trim": 1.0, "gap": 90, "layers": [
		{"wave": "noise", "lp": 0.5, "lp2": 0.08, "t": 0.34, "a": 0.002, "dec": 1.6, "vol": 0.7},
		{"wave": "sine", "f": 130, "f2": 36, "bend": 2.5, "t": 0.38, "a": 0.003, "vol": 0.9},
		{"wave": "tri", "f": 360, "f2": 90, "bend": 2.5, "t": 0.2, "a": 0.002, "vol": 0.45},
		{"wave": "noise", "hp": true, "t": 0.02, "a": 0.0, "vol": 0.4}]},
	# ---------------------------------------------------------------- hits
	"hit": {"role": "hit", "gap": 35, "layers": [             # a small filtered thump
		{"wave": "noise", "lp": 0.35, "t": 0.035, "a": 0.001, "dec": 3.0, "vol": 0.6},
		{"wave": "tri", "f": 340, "f2": 140, "bend": 2.0, "t": 0.04, "a": 0.001, "vol": 0.5}]},
	"hit_puff": {"role": "hit", "gap": 40, "layers": [
		{"wave": "noise", "lp": 0.2, "t": 0.07, "a": 0.003, "vol": 0.6},
		{"wave": "sine", "f": 260, "f2": 120, "t": 0.06, "a": 0.002, "vol": 0.4},
		{"wave": "tri", "f": 520, "f2": 260, "t": 0.04, "a": 0.002, "vol": 0.2}]},
	"hit_soft": {"role": "hit", "trim": -2.0, "gap": 110, "layers": [
		{"wave": "noise", "hp": true, "t": 0.035, "a": 0.003, "vol": 0.5},
		{"wave": "sine", "f": 2400, "f2": 3000, "t": 0.03, "a": 0.002, "vol": 0.2}]},
	# a small accent in the hero s element on top of a hit (at most seven a second)
	"el_frost": {"role": "hit", "trim": -1.0, "gap": 140, "layers": [      # a glassy tink
		{"wave": "sine", "f": 3100, "f2": 2500, "t": 0.06, "dec": 3.0, "vol": 0.5},
		{"wave": "sine", "f": 4200, "f2": 4200, "t": 0.04, "vol": 0.25, "delay": 0.012}]},
	"el_solar": {"role": "hit", "trim": -1.0, "gap": 140, "layers": [      # a lick of flame
		{"wave": "noise", "lp": 0.6, "lp2": 0.2, "t": 0.09, "a": 0.01, "vol": 0.6},
		{"wave": "sine", "f": 700, "f2": 300, "t": 0.06, "vol": 0.15}]},
	"el_scavenger": {"role": "hit", "trim": -1.0, "gap": 140, "layers": [  # a zap
		{"wave": "square", "f": 2200, "f2": 900, "t": 0.05, "trem": 90.0, "vol": 0.3},
		{"wave": "noise", "hp": true, "t": 0.03, "a": 0.0, "vol": 0.4}]},
	"el_ion": {"role": "hit", "trim": -1.0, "gap": 140, "layers": [        # a clean ping
		{"wave": "sine", "f": 1800, "f2": 2600, "t": 0.045, "vol": 0.5}]},
	"el_void": {"role": "hit", "trim": -1.0, "gap": 140, "layers": [       # a dark wobble
		{"wave": "sine", "f": 320, "f2": 160, "t": 0.09, "vib": 25.0, "vibd": 0.1, "vol": 0.6},
		{"wave": "tri", "f": 640, "f2": 320, "t": 0.06, "vol": 0.25}]},
	"el_nightmare": {"role": "hit", "trim": -1.0, "gap": 140, "layers": [  # a slice
		{"wave": "saw", "f": 900, "f2": 500, "t": 0.05, "lp": 0.3, "vol": 0.4},
		{"wave": "noise", "hp": true, "t": 0.02, "a": 0.0, "vol": 0.3}]},
	"kill": {"role": "kill", "gap": 45, "layers": [           # a soft burst with a small bright pop
		{"wave": "noise", "lp": 0.45, "lp2": 0.1, "t": 0.12, "a": 0.002, "vol": 0.6},
		{"wave": "tri", "f": 300, "f2": 90, "bend": 2.5, "t": 0.13, "a": 0.002, "vol": 0.6},
		{"wave": "sine", "f": 900, "f2": 1700, "t": 0.04, "a": 0.0, "vol": 0.18, "delay": 0.015}]},
	"boss_hit": {"role": "heavy", "trim": -3.0, "gap": 70, "layers": [
		{"wave": "tri", "f": 220, "f2": 90, "bend": 2.0, "t": 0.09, "a": 0.002, "vol": 0.7},
		{"wave": "noise", "lp": 0.3, "t": 0.06, "a": 0.0, "vol": 0.5},
		{"wave": "square", "f": 440, "f2": 200, "t": 0.04, "lp": 0.4, "vol": 0.15}]},
	"weak": {"role": "heavy", "gap": 90, "layers": [          # the weak point: a bright ring on the thud
		{"wave": "sine", "f": 1568, "f2": 1568, "t": 0.13, "a": 0.001, "h2": 0.2, "vol": 0.4},
		{"wave": "sine", "f": 2349, "f2": 2349, "t": 0.1, "a": 0.001, "vol": 0.25},
		{"wave": "tri", "f": 260, "f2": 110, "t": 0.08, "a": 0.002, "vol": 0.5},
		{"wave": "noise", "lp": 0.3, "t": 0.05, "a": 0.0, "vol": 0.4}]},
	"boss_kill": {"role": "big", "duck": 8.0, "layers": [     # two blasts and a long fall
		{"wave": "noise", "lp": 0.6, "lp2": 0.05, "t": 1.1, "a": 0.005, "dec": 1.5, "vol": 0.7},
		{"wave": "sine", "f": 140, "f2": 30, "bend": 2.0, "t": 1.2, "a": 0.005, "vol": 0.4},
		{"wave": "saw", "f": 500, "f2": 70, "bend": 2.0, "t": 0.6, "lp": 0.35, "vol": 0.45, "delay": 0.04},
		{"wave": "tri", "f": 800, "f2": 200, "t": 0.5, "vol": 0.3, "delay": 0.1},
		{"wave": "noise", "lp": 0.4, "lp2": 0.1, "t": 0.5, "a": 0.003, "vol": 0.4, "delay": 0.28},
		{"wave": "tri", "f": 240, "f2": 70, "bend": 2.0, "t": 0.7, "vol": 0.5, "delay": 0.28}]},
	# ---------------------------------------------------------------- pickups
	"gem": {"role": "pickup", "gap": 25, "layers": [
		{"wave": "sine", "f": 1320, "f2": 1760, "t": 0.07, "a": 0.002, "h2": 0.15, "vol": 0.5}]},
	"coin": {"role": "pickup", "gap": 25, "layers": [
		{"wave": "sine", "f": 1976, "f2": 1976, "t": 0.05, "a": 0.002, "vol": 0.4},
		{"wave": "sine", "f": 2637, "f2": 2637, "t": 0.09, "a": 0.001, "h2": 0.1, "vol": 0.4, "delay": 0.045}]},
	"caught": {"role": "ui", "trim": -3.0, "gap": 150, "layers": [   # a runner stopped: a quick bright "got it"
		{"wave": "sine", "f": 988, "f2": 1480, "bend": 0.6, "t": 0.07, "vol": 0.45},
		{"wave": "sine", "f": 1976, "f2": 1976, "t": 0.14, "h2": 0.15, "vol": 0.3, "delay": 0.06}]},
	"crate": {"role": "ui", "gap": 200, "layers": [           # a supply crate cracks open, then a chime
		{"wave": "noise", "lp": 0.3, "t": 0.08, "a": 0.001, "dec": 2.5, "vol": 0.6},
		{"wave": "tri", "f": 400, "f2": 150, "t": 0.08, "vol": 0.5},
		{"wave": "sine", "f": 1319, "f2": 1319, "t": 0.2, "h2": 0.2, "vol": 0.3, "delay": 0.08},
		{"wave": "sine", "f": 1976, "f2": 1976, "t": 0.26, "h2": 0.2, "vol": 0.25, "delay": 0.16}]},
	"streak": {"role": "ui", "trim": -3.0, "gap": 300, "layers": [
		{"wave": "sine", "f": 880, "f2": 1320, "t": 0.09, "vol": 0.4},
		{"wave": "sine", "f": 1760, "f2": 1760, "t": 0.14, "h2": 0.15, "vol": 0.3, "delay": 0.07}]},
	# ---------------------------------------------------------------- cards and levels
	"card_open": {"role": "ui", "layers": [
		{"wave": "sine", "f": 660, "f2": 880, "t": 0.12, "a": 0.01, "vol": 0.4},
		{"wave": "sine", "f": 990, "f2": 1320, "t": 0.2, "a": 0.01, "vol": 0.35, "delay": 0.1},
		{"wave": "noise", "hp": true, "t": 0.1, "a": 0.04, "vol": 0.08}]},
	"card": {"role": "ui", "buzz": 12, "layers": [            # three notes up a major chord
		{"wave": "sine", "f": 880, "f2": 880, "t": 0.09, "a": 0.004, "h2": 0.2, "vol": 0.4},
		{"wave": "sine", "f": 1109, "f2": 1109, "t": 0.14, "a": 0.004, "h2": 0.2, "vol": 0.4, "delay": 0.07},
		{"wave": "sine", "f": 1319, "f2": 1319, "t": 0.28, "a": 0.004, "h2": 0.2, "vol": 0.4, "delay": 0.14}]},
	"level": {"role": "ui", "layers": [                       # two notes, a fifth apart
		{"wave": "tri", "f": 523, "f2": 523, "t": 0.1, "a": 0.004, "vol": 0.45},
		{"wave": "tri", "f": 784, "f2": 784, "t": 0.2, "a": 0.004, "vol": 0.45, "delay": 0.09},
		{"wave": "sine", "f": 1568, "f2": 1568, "t": 0.16, "a": 0.004, "vol": 0.1, "delay": 0.09}]},
	"evolve": {"role": "big", "duck": 6.0, "buzz": 25, "layers": [   # a swell into a bright chord
		{"wave": "noise", "lp": 0.1, "lp2": 0.6, "t": 0.45, "a": 0.4, "dec": 1.0, "vol": 0.3},
		{"wave": "sine", "f": 220, "f2": 880, "bend": 0.7, "t": 0.45, "a": 0.2, "dec": 1.0, "vol": 0.4},
		{"wave": "sine", "f": 587, "f2": 587, "t": 0.9, "a": 0.005, "dec": 1.6, "h2": 0.2, "vol": 0.3, "delay": 0.42},
		{"wave": "sine", "f": 740, "f2": 740, "t": 0.9, "a": 0.005, "dec": 1.6, "h2": 0.2, "vol": 0.3, "delay": 0.42},
		{"wave": "sine", "f": 880, "f2": 880, "t": 0.9, "a": 0.005, "dec": 1.6, "h2": 0.2, "vol": 0.3, "delay": 0.42},
		{"wave": "sine", "f": 1175, "f2": 1175, "t": 1.0, "a": 0.005, "dec": 1.6, "h2": 0.2, "vol": 0.3, "delay": 0.42},
		{"wave": "sine", "f": 2349, "f2": 2349, "t": 0.7, "a": 0.05, "vib": 7.0, "vibd": 0.004, "vol": 0.12, "delay": 0.5}]},
	# ---------------------------------------------------------------- the hero and the base in trouble
	"shield": {"role": "base", "trim": -4.0, "gap": 80, "layers": [
		{"wave": "sine", "f": 520, "f2": 300, "t": 0.14, "a": 0.003, "h2": 0.3, "vol": 0.5},
		{"wave": "sine", "f": 1400, "f2": 900, "t": 0.06, "a": 0.002, "vol": 0.2},
		{"wave": "noise", "hp": true, "t": 0.04, "a": 0.0, "vol": 0.22}]},
	"shield_break": {"role": "base", "trim": 1.0, "duck": 4.0, "layers": [   # glass giving way
		{"wave": "noise", "hp": true, "t": 0.25, "a": 0.001, "dec": 1.5, "vol": 0.5},
		{"wave": "sine", "f": 2100, "f2": 700, "bend": 2.0, "t": 0.3, "vol": 0.4},
		{"wave": "sine", "f": 2800, "f2": 1100, "t": 0.22, "vol": 0.25, "delay": 0.03},
		{"wave": "tri", "f": 300, "f2": 80, "bend": 2.0, "t": 0.3, "vol": 0.5}]},
	"hull": {"role": "base", "gap": 80, "layers": [          # a hit on bare metal: a low thud under a dull clank (the hero s "hurt" is a falling buzz an octave up)
		{"wave": "sine", "f": 110, "f2": 46, "bend": 2.0, "t": 0.28, "a": 0.003, "h2": 0.35, "h3": 0.2, "vol": 0.6},
		{"wave": "tri", "f": 330, "f2": 150, "bend": 2.0, "t": 0.16, "a": 0.002, "vol": 0.55},
		{"wave": "noise", "lp": 0.22, "t": 0.14, "a": 0.0, "vol": 0.5},
		{"wave": "square", "f": 660, "f2": 330, "t": 0.05, "lp": 0.25, "vol": 0.2}]},
	"base_low": {"role": "base", "trim": -2.0, "gap": 4000, "layers": [   # the hull is under a quarter: two low notes falling (the hero s low_hp is two high beeps on one note); at most every 4 s, and only on a hit
		{"wave": "tri", "f": 294, "f2": 294, "t": 0.2, "a": 0.01, "dec": 1.2, "h2": 0.3, "vol": 0.5},
		{"wave": "sine", "f": 588, "f2": 588, "t": 0.16, "a": 0.01, "dec": 1.5, "vol": 0.18},
		{"wave": "tri", "f": 208, "f2": 196, "t": 0.34, "a": 0.01, "dec": 1.2, "h2": 0.3, "vol": 0.55, "delay": 0.22},
		{"wave": "sine", "f": 416, "f2": 392, "t": 0.26, "a": 0.01, "dec": 1.5, "vol": 0.18, "delay": 0.22}]},
	"base_fall": {"role": "big", "trim": -1.0, "duck": 6.0, "layers": [   # THE BASE FALL: the dome gives way (glass), then a long low rumble dying out
		{"wave": "noise", "hp": true, "t": 0.3, "a": 0.001, "dec": 1.5, "vol": 0.45},
		{"wave": "sine", "f": 1800, "f2": 500, "bend": 2.0, "t": 0.35, "vol": 0.3},
		{"wave": "noise", "lp": 0.3, "lp2": 0.05, "t": 1.1, "a": 0.01, "dec": 1.3, "vol": 0.6, "delay": 0.05},
		{"wave": "sine", "f": 150, "f2": 40, "bend": 1.5, "t": 1.1, "a": 0.005, "h2": 0.4, "h3": 0.25, "vol": 0.8, "delay": 0.05},
		{"wave": "tri", "f": 300, "f2": 110, "bend": 1.5, "t": 0.8, "a": 0.005, "vol": 0.3, "delay": 0.05}]},
	"hurt": {"role": "alert", "gap": 120, "layers": [
		{"wave": "saw", "f": 520, "f2": 160, "bend": 1.5, "t": 0.2, "a": 0.003, "lp": 0.4, "vol": 0.5},
		{"wave": "sine", "f": 260, "f2": 130, "t": 0.16, "a": 0.003, "vol": 0.3},
		{"wave": "noise", "lp": 0.5, "t": 0.09, "a": 0.0, "vol": 0.35}]},
	"low_hp": {"role": "alert", "trim": -3.0, "gap": 2600, "layers": [   # two short beeps, at most every 2.6 s
		{"wave": "square", "f": 740, "f2": 740, "t": 0.09, "a": 0.004, "lp": 0.35, "dec": 1.0, "vol": 0.4},
		{"wave": "square", "f": 740, "f2": 740, "t": 0.09, "a": 0.004, "lp": 0.35, "dec": 1.0, "vol": 0.4, "delay": 0.16}]},
	# ---------------------------------------------------------------- the enemy
	"spit": {"role": "enemy", "gap": 120, "layers": [
		{"wave": "saw", "f": 300, "f2": 760, "t": 0.22, "a": 0.02, "lp": 0.35, "vol": 0.5},
		{"wave": "noise", "lp": 0.5, "t": 0.12, "a": 0.02, "vol": 0.25, "delay": 0.1}]},
	"lane": {"role": "enemy", "gap": 200, "layers": [         # a runner s lane lights up: two quick blips
		{"wave": "square", "f": 1245, "f2": 1245, "t": 0.05, "a": 0.003, "lp": 0.3, "dec": 1.0, "vol": 0.35},
		{"wave": "square", "f": 1480, "f2": 1480, "t": 0.06, "a": 0.003, "lp": 0.3, "dec": 1.0, "vol": 0.35, "delay": 0.08}]},
	"warn": {"role": "enemy", "trim": 1.0, "gap": 300, "layers": [   # a hazard closing on the hero: a rising flutter
		{"wave": "sine", "f": 600, "f2": 900, "t": 0.28, "a": 0.03, "dec": 1.0, "trem": 18.0, "h2": 0.2, "vol": 0.45}]},
	"wave": {"role": "ui", "trim": -2.0, "unhush": true, "layers": [
		{"wave": "sine", "f": 440, "f2": 660, "t": 0.16, "a": 0.02, "vol": 0.4},
		{"wave": "sine", "f": 660, "f2": 880, "t": 0.22, "a": 0.02, "vol": 0.35, "delay": 0.12}]},
	"wave_clear": {"role": "ui", "trim": -5.0, "gap": 1500, "layers": [   # c2a: a wave CLEARED: one soft bell with a higher shimmer, quieter than the next wave's call (written blind, nobody has heard it)
		{"wave": "sine", "f": 1047, "f2": 1047, "t": 0.2, "a": 0.004, "dec": 1.6, "h2": 0.2, "vol": 0.4},
		{"wave": "sine", "f": 1568, "f2": 1568, "t": 0.26, "a": 0.006, "dec": 1.8, "vol": 0.2, "delay": 0.06}]},
	"boss": {"role": "big", "duck": 6.0, "layers": [          # a low growl, with a sour pair of notes a phone can play
		{"wave": "saw", "f": 110, "f2": 65, "t": 1.1, "a": 0.08, "dec": 1.2, "lp": 0.45, "vol": 0.4},
		{"wave": "square", "f": 55, "f2": 55, "t": 1.1, "a": 0.1, "dec": 1.2, "lp": 0.3, "vol": 0.12},
		{"wave": "tri", "f": 330, "f2": 196, "t": 1.0, "a": 0.1, "dec": 1.2, "vib": 6.0, "vibd": 0.02, "vol": 0.5},
		{"wave": "tri", "f": 311, "f2": 185, "t": 1.0, "a": 0.1, "dec": 1.2, "vol": 0.3},
		{"wave": "noise", "lp": 0.08, "lp2": 0.3, "t": 0.9, "a": 0.5, "dec": 1.0, "vol": 0.25}]},
	"sp_hum": {"role": "big", "trim": -7.0, "duck": 9.0, "gap": 2000, "layers": [   # SET-PIECES (battle.gd): the quiet before the burst, a low hum about three seconds long
		{"wave": "sine", "f": 98, "f2": 92, "t": 3.0, "a": 0.7, "dec": 0.6, "trem": 3.0, "h2": 0.5, "h3": 0.3, "vol": 0.5},   # (its overtones carry it on a phone speaker)
		{"wave": "tri", "f": 196, "f2": 185, "t": 2.8, "a": 0.9, "dec": 0.8, "vib": 2.0, "vibd": 0.01, "vol": 0.3},
		{"wave": "noise", "lp": 0.06, "t": 2.8, "a": 1.0, "dec": 1.0, "vol": 0.2}]},
	# ---------------------------------------------------------------- the base and the hero s moves
	"pulse_ready": {"role": "ui", "trim": -3.0, "gap": 1500, "layers": [   # the Core Pulse is READY (c1base): two soft bell notes rising, once
		{"wave": "sine", "f": 659, "f2": 659, "t": 0.22, "a": 0.004, "dec": 1.6, "h2": 0.25, "vol": 0.4},
		{"wave": "sine", "f": 988, "f2": 988, "t": 0.42, "a": 0.004, "dec": 1.6, "h2": 0.25, "vol": 0.45, "delay": 0.11},
		{"wave": "sine", "f": 1976, "f2": 1976, "t": 0.3, "a": 0.01, "dec": 2.0, "vol": 0.1, "delay": 0.11}]},
	"pulse": {"role": "big", "trim": -1.0, "duck": 5.0, "layers": [   # Core Pulse: a quick charge, then the wall goes out
		{"wave": "sine", "f": 200, "f2": 800, "bend": 0.5, "t": 0.18, "a": 0.02, "dec": 1.0, "vol": 0.4},
		{"wave": "noise", "lp": 0.6, "lp2": 0.1, "t": 0.6, "a": 0.004, "dec": 1.6, "vol": 0.5, "delay": 0.16},
		{"wave": "sine", "f": 160, "f2": 50, "t": 0.6, "a": 0.004, "vol": 0.35, "delay": 0.16},
		{"wave": "tri", "f": 520, "f2": 260, "t": 0.5, "a": 0.004, "vib": 9.0, "vibd": 0.03, "vol": 0.4, "delay": 0.16},
		{"wave": "sine", "f": 1040, "f2": 1040, "t": 0.5, "a": 0.004, "vol": 0.15, "delay": 0.16}]},
	"ab_rook": {"role": "big", "trim": -3.0, "duck": 4.0, "layers": [     # Volley: three quick rising shots
		{"wave": "square", "f": 700, "f2": 500, "t": 0.07, "lp": 0.4, "vol": 0.4},
		{"wave": "square", "f": 900, "f2": 650, "t": 0.07, "lp": 0.4, "vol": 0.4, "delay": 0.07},
		{"wave": "square", "f": 1200, "f2": 800, "t": 0.12, "lp": 0.4, "vol": 0.45, "delay": 0.14},
		{"wave": "sine", "f": 350, "f2": 700, "t": 0.3, "a": 0.05, "dec": 1.0, "vol": 0.3},
		{"wave": "noise", "hp": true, "t": 0.03, "a": 0.0, "vol": 0.25, "delay": 0.14}]},
	"ab_sparks": {"role": "big", "trim": -3.0, "duck": 4.0, "layers": [   # Overload: a crackling rise and a snap
		{"wave": "square", "f": 180, "f2": 1400, "bend": 0.5, "t": 0.3, "a": 0.02, "dec": 1.0, "trem": 55.0, "vol": 0.4},
		{"wave": "noise", "hp": true, "t": 0.35, "a": 0.1, "dec": 1.0, "trem": 40.0, "vol": 0.35},
		{"wave": "sine", "f": 2400, "f2": 1200, "t": 0.2, "vol": 0.3, "delay": 0.28}]},
	"ab_frost": {"role": "big", "trim": -3.0, "duck": 4.0, "layers": [    # Whiteout: wind and ice bells
		{"wave": "noise", "hp": true, "t": 0.7, "a": 0.25, "dec": 1.3, "vol": 0.4},
		{"wave": "sine", "f": 2637, "f2": 2637, "t": 0.5, "a": 0.002, "vol": 0.25, "delay": 0.1},
		{"wave": "sine", "f": 3520, "f2": 3520, "t": 0.45, "a": 0.002, "vol": 0.2, "delay": 0.2},
		{"wave": "sine", "f": 1760, "f2": 1319, "t": 0.6, "a": 0.05, "vib": 5.0, "vibd": 0.01, "vol": 0.2}]},
	"ab_hollow": {"role": "big", "trim": -3.0, "duck": 4.0, "layers": [   # Phase Storm: a falling, wavering hum
		{"wave": "sine", "f": 400, "f2": 100, "bend": 0.8, "t": 0.5, "a": 0.02, "vib": 12.0, "vibd": 0.08, "vol": 0.5},
		{"wave": "tri", "f": 800, "f2": 200, "bend": 0.8, "t": 0.5, "a": 0.02, "vib": 12.0, "vibd": 0.08, "vol": 0.3},
		{"wave": "noise", "lp": 0.15, "t": 0.5, "a": 0.2, "vol": 0.3}]},
	"ab_nyx": {"role": "big", "trim": -3.0, "duck": 4.0, "layers": [      # Execute: a slash, then a dark pair of notes
		{"wave": "saw", "f": 1600, "f2": 300, "bend": 3.0, "t": 0.14, "lp": 0.4, "vol": 0.5},
		{"wave": "noise", "hp": true, "t": 0.1, "a": 0.0, "vol": 0.4},
		{"wave": "tri", "f": 392, "f2": 392, "t": 0.4, "vol": 0.4, "delay": 0.1},
		{"wave": "tri", "f": 466, "f2": 466, "t": 0.4, "vol": 0.25, "delay": 0.1}]},
	"ab_ember": {"role": "big", "trim": -3.0, "duck": 4.0, "layers": [    # Firestorm: a roar with a crackle
		{"wave": "noise", "lp": 0.3, "lp2": 0.7, "t": 0.7, "a": 0.2, "dec": 1.2, "vol": 0.5},
		{"wave": "sine", "f": 110, "f2": 70, "t": 0.6, "a": 0.05, "vol": 0.2},
		{"wave": "tri", "f": 440, "f2": 294, "t": 0.5, "a": 0.1, "vol": 0.35},
		{"wave": "noise", "hp": true, "t": 0.5, "a": 0.1, "trem": 23.0, "vol": 0.15, "delay": 0.1}]},
	# ---------------------------------------------------------------- the end of a fight
	# (stings of about three seconds; the fight music stays low under the result screen)
	"win": {"role": "big", "hush": 9.0, "buzz": 30, "layers": [   # C E G, then a held C chord with a glint
		{"wave": "sine", "f": 523, "f2": 523, "t": 0.16, "a": 0.004, "h2": 0.25, "h3": 0.1, "vol": 0.4},
		{"wave": "sine", "f": 659, "f2": 659, "t": 0.16, "a": 0.004, "h2": 0.25, "h3": 0.1, "vol": 0.4, "delay": 0.13},
		{"wave": "sine", "f": 784, "f2": 784, "t": 0.16, "a": 0.004, "h2": 0.25, "h3": 0.1, "vol": 0.4, "delay": 0.26},
		{"wave": "sine", "f": 1047, "f2": 1047, "t": 2.4, "a": 0.004, "dec": 1.8, "h2": 0.25, "h3": 0.1, "vol": 0.4, "delay": 0.4},
		{"wave": "sine", "f": 784, "f2": 784, "t": 2.2, "a": 0.004, "dec": 1.8, "h2": 0.2, "vol": 0.3, "delay": 0.4},
		{"wave": "sine", "f": 1319, "f2": 1319, "t": 2.2, "a": 0.004, "dec": 1.8, "h2": 0.2, "vol": 0.28, "delay": 0.4},
		{"wave": "sine", "f": 523, "f2": 523, "t": 2.2, "a": 0.004, "dec": 1.8, "h2": 0.2, "vol": 0.25, "delay": 0.4},
		{"wave": "tri", "f": 262, "f2": 262, "t": 2.0, "a": 0.01, "dec": 1.6, "vol": 0.3, "delay": 0.4},
		{"wave": "tri", "f": 131, "f2": 131, "t": 2.0, "a": 0.01, "dec": 1.6, "vol": 0.25, "delay": 0.4},
		{"wave": "noise", "hp": true, "t": 0.5, "a": 0.1, "vol": 0.07, "delay": 0.3},
		{"wave": "sine", "f": 1568, "f2": 1568, "t": 0.5, "a": 0.004, "vol": 0.15, "delay": 0.8},
		{"wave": "sine", "f": 2093, "f2": 2093, "t": 1.6, "a": 0.004, "vib": 6.0, "vibd": 0.004, "vol": 0.12, "delay": 1.05}]},
	"lose": {"role": "big", "trim": -2.0, "hush": 9.0, "layers": [   # A F D falling, then a low D that fades
		{"wave": "tri", "f": 440, "f2": 440, "t": 0.4, "a": 0.02, "dec": 1.4, "vol": 0.45},
		{"wave": "tri", "f": 349, "f2": 349, "t": 0.45, "a": 0.02, "dec": 1.4, "vol": 0.45, "delay": 0.34},
		{"wave": "tri", "f": 294, "f2": 294, "t": 0.5, "a": 0.02, "dec": 1.4, "vol": 0.45, "delay": 0.72},
		{"wave": "tri", "f": 220, "f2": 220, "t": 1.9, "a": 0.03, "dec": 1.5, "vib": 4.5, "vibd": 0.008, "vol": 0.4, "delay": 1.1},
		{"wave": "tri", "f": 147, "f2": 147, "t": 1.9, "a": 0.03, "dec": 1.5, "vol": 0.2, "delay": 1.1},
		{"wave": "sine", "f": 294, "f2": 294, "t": 1.7, "a": 0.03, "dec": 1.5, "h2": 0.4, "h3": 0.15, "vol": 0.4, "delay": 1.1},
		{"wave": "sine", "f": 73, "f2": 73, "t": 1.9, "a": 0.03, "dec": 1.5, "vol": 0.1, "delay": 1.1},
		{"wave": "noise", "lp": 0.1, "t": 1.5, "a": 0.3, "vol": 0.1, "delay": 1.1}]},
	# ---------------------------------------------------------------- menus
	"upgrade": {"role": "ui", "buzz": 12, "layers": [
		{"wave": "sine", "f": 500, "f2": 1500, "bend": 0.7, "t": 0.18, "a": 0.005, "vol": 0.4},
		{"wave": "sine", "f": 1500, "f2": 1500, "t": 0.22, "a": 0.002, "h2": 0.15, "vol": 0.3, "delay": 0.16},
		{"wave": "sine", "f": 2250, "f2": 2250, "t": 0.15, "a": 0.002, "vol": 0.1, "delay": 0.16}]},
	"merge": {"role": "ui", "trim": 1.0, "buzz": 15, "layers": [
		{"wave": "noise", "lp": 0.1, "lp2": 0.5, "t": 0.38, "a": 0.2, "dec": 1.0, "vol": 0.3},
		{"wave": "sine", "f": 300, "f2": 1200, "bend": 0.8, "t": 0.4, "a": 0.05, "dec": 1.0, "vol": 0.35},
		{"wave": "sine", "f": 1760, "f2": 1760, "t": 0.32, "a": 0.004, "h2": 0.2, "vol": 0.4, "delay": 0.4},
		{"wave": "sine", "f": 1319, "f2": 1319, "t": 0.3, "a": 0.004, "vol": 0.2, "delay": 0.4}]},
	"buy": {"role": "ui", "buzz": 12, "layers": [             # two notes up a fifth, with a coin s glint
		{"wave": "sine", "f": 1047, "f2": 1047, "t": 0.08, "a": 0.003, "h2": 0.2, "vol": 0.4},
		{"wave": "sine", "f": 1568, "f2": 1568, "t": 0.22, "a": 0.003, "h2": 0.2, "vol": 0.4, "delay": 0.08},
		{"wave": "sine", "f": 3136, "f2": 3136, "t": 0.1, "a": 0.002, "vol": 0.08, "delay": 0.08}]},
	"claim": {"role": "ui", "buzz": 12, "layers": [           # three notes up: G D G
		{"wave": "sine", "f": 784, "f2": 784, "t": 0.08, "a": 0.003, "h2": 0.2, "vol": 0.4},
		{"wave": "sine", "f": 1175, "f2": 1175, "t": 0.1, "a": 0.003, "h2": 0.2, "vol": 0.4, "delay": 0.07},
		{"wave": "sine", "f": 1568, "f2": 1568, "t": 0.26, "a": 0.003, "h2": 0.2, "vol": 0.4, "delay": 0.14}]},
	"reveal": {"role": "ui", "trim": 2.0, "duck": 3.0, "buzz": 18, "layers": [   # a rare card turns over: a run up to a ringing top note
		{"wave": "sine", "f": 1319, "f2": 1319, "t": 0.1, "a": 0.002, "h2": 0.2, "vol": 0.35},
		{"wave": "sine", "f": 1661, "f2": 1661, "t": 0.1, "a": 0.002, "h2": 0.2, "vol": 0.35, "delay": 0.06},
		{"wave": "sine", "f": 1976, "f2": 1976, "t": 0.1, "a": 0.002, "h2": 0.2, "vol": 0.35, "delay": 0.12},
		{"wave": "sine", "f": 2637, "f2": 2637, "t": 0.55, "a": 0.002, "h2": 0.2, "vol": 0.4, "delay": 0.18},
		{"wave": "noise", "hp": true, "t": 0.15, "a": 0.02, "vol": 0.1, "delay": 0.16}]},
	"unlock": {"role": "big", "trim": -2.0, "duck": 6.0, "buzz": 20, "layers": [   # something new: a sweep into a G chord
		{"wave": "noise", "lp": 0.1, "lp2": 0.5, "t": 0.3, "a": 0.25, "dec": 1.0, "vol": 0.25},
		{"wave": "sine", "f": 392, "f2": 784, "bend": 0.7, "t": 0.3, "a": 0.1, "dec": 1.0, "vol": 0.35},
		{"wave": "sine", "f": 784, "f2": 784, "t": 1.0, "a": 0.004, "dec": 1.7, "h2": 0.2, "vol": 0.3, "delay": 0.28},
		{"wave": "sine", "f": 988, "f2": 988, "t": 1.0, "a": 0.004, "dec": 1.7, "h2": 0.2, "vol": 0.3, "delay": 0.28},
		{"wave": "sine", "f": 1175, "f2": 1175, "t": 1.0, "a": 0.004, "dec": 1.7, "h2": 0.2, "vol": 0.3, "delay": 0.28},
		{"wave": "sine", "f": 1568, "f2": 1568, "t": 1.1, "a": 0.004, "dec": 1.7, "h2": 0.2, "vol": 0.3, "delay": 0.28},
		{"wave": "sine", "f": 3136, "f2": 3136, "t": 0.5, "a": 0.02, "vol": 0.08, "delay": 0.5}]},
	"ascend": {"role": "big", "duck": 8.0, "buzz": 35, "layers": [   # the biggest menu moment: a long rise, then a full C chord
		{"wave": "noise", "lp": 0.08, "lp2": 0.6, "t": 0.72, "a": 0.6, "dec": 1.0, "vol": 0.3},
		{"wave": "sine", "f": 196, "f2": 784, "bend": 0.8, "t": 0.72, "a": 0.3, "dec": 1.0, "vol": 0.4},
		{"wave": "tri", "f": 98, "f2": 196, "bend": 0.8, "t": 0.72, "a": 0.3, "dec": 1.0, "vol": 0.3},
		{"wave": "noise", "hp": true, "t": 0.25, "a": 0.001, "vol": 0.2, "delay": 0.68},
		{"wave": "sine", "f": 523, "f2": 523, "t": 1.5, "a": 0.004, "dec": 1.6, "h2": 0.25, "vol": 0.3, "delay": 0.68},
		{"wave": "sine", "f": 659, "f2": 659, "t": 1.5, "a": 0.004, "dec": 1.6, "h2": 0.25, "vol": 0.28, "delay": 0.68},
		{"wave": "sine", "f": 784, "f2": 784, "t": 1.5, "a": 0.004, "dec": 1.6, "h2": 0.25, "vol": 0.28, "delay": 0.68},
		{"wave": "sine", "f": 1047, "f2": 1047, "t": 1.6, "a": 0.004, "dec": 1.6, "h2": 0.25, "vol": 0.3, "delay": 0.68},
		{"wave": "sine", "f": 1319, "f2": 1319, "t": 1.5, "a": 0.004, "dec": 1.6, "h2": 0.2, "vol": 0.2, "delay": 0.68},
		{"wave": "tri", "f": 131, "f2": 131, "t": 1.4, "a": 0.01, "dec": 1.5, "vol": 0.3, "delay": 0.68},
		{"wave": "tri", "f": 262, "f2": 262, "t": 1.4, "a": 0.01, "dec": 1.5, "vol": 0.25, "delay": 0.68},
		{"wave": "sine", "f": 2093, "f2": 2093, "t": 1.2, "a": 0.02, "vib": 6.0, "vibd": 0.004, "vol": 0.1, "delay": 0.85},
		{"wave": "sine", "f": 2637, "f2": 2637, "t": 1.0, "a": 0.02, "vib": 6.5, "vibd": 0.004, "vol": 0.08, "delay": 1.0}]},
}

# heroes without an ability sound of their own yet borrow the one closest in character
const ALIAS := {"ab_orbit": "ab_rook", "ab_gizmo": "ab_sparks", "ab_tundra": "ab_frost", "ab_inkwell": "ab_hollow", "ab_mirage": "ab_nyx", "ab_blaze": "ab_ember", "ab_cinder": "ab_ember", "ab_tusk": "ab_frost", "ab_prism": "ab_rook", "ab_arc": "ab_sparks", "ab_solstice": "ab_sparks", "ab_berg": "ab_frost"}

# the order the helper thread builds them in: what a fight needs in its first second comes first
const WARM_FIRST := ["tap", "shot_pellet", "shot_ball", "stream", "shot_heavy", "shot_charge", "hit", "hit_puff", "hit_soft", "boom",
	"kill", "gem", "coin", "wave", "spit", "shield", "hurt", "hull", "level", "card_open", "card"]

static func apply_from(save: Dictionary) -> void:
	volume = clampf(float(save.get("sfx_vol", 1.0)), 0.0, 1.0)
	enabled = bool(save.get("sound_on", true))
	haptics = bool(save.get("haptics", true))

static func set_volume(v: float) -> void:
	volume = clampf(v, 0.0, 1.0)

static func set_on(on: bool) -> void:
	enabled = on

# A short tick of vibration (Settings > Vibration). 10-20 ms = a small thing, 30-60 = a big one.
# Every haptic goes through Haptic now (MOTION-STANDARD.md 3.10); this name stays for the old callers.
static func buzz(ms: int) -> void:
	Haptic.buzz(ms)

# the menu sounds whose buzz becomes the phone's own CONFIRM tick when Native is there (Haptic.confirm)
const SYSTEM_CONFIRM := ["buy", "claim", "upgrade", "merge"]

# Play a sound. pitch 1.0 = as built; vol_db on top of the sound's own level.
static func play(name: String, pitch: float = 1.0, vol_db: float = 0.0) -> void:
	if not DEFS.has(name):
		name = String(ALIAS.get(name, "level" if name.begins_with("ab_") else ""))   # a newer hero borrows the nearest ability sound
		if not DEFS.has(name):
			return
	var def: Dictionary = DEFS[name]
	var now := Time.get_ticks_msec()
	var gap := int(def.get("gap", 0))
	if gap > 0 and now - int(_last.get(name, -100000)) < gap:
		return
	_last[name] = now
	if def.has("buzz"):   # the tick comes with the moment, sound on or off
		if SYSTEM_CONFIRM.has(name) and Haptic.available():
			Haptic.confirm()   # (phase 7) a purchase, claim or upgrade: the phone's own CONFIRM tick
		else:
			buzz(int(def.buzz))
	if not enabled:
		return
	if not _ready():
		return
	var st := _stream(name)
	if st == null:
		return
	var role: Array = ROLE_DB.get(String(def.get("role", "ui")), ROLE_DB["ui"])
	var rank: int = int(role[1])
	var k := _free_player(rank)
	if k < 0:
		return   # everything playing matters more than this one
	var vary: float = float(def.get("vary", role[2]))
	if vary > 0.0:
		pitch *= randf_range(1.0 - vary, 1.0 + vary)
	var p: AudioStreamPlayer = _players[k]
	_prio[k] = rank
	p.stream = st
	p.pitch_scale = clampf(pitch, 0.5, 2.0)
	p.volume_db = minf(vol_db, 3.0) + linear_to_db(maxf(volume, 0.01))
	p.play()
	if def.has("hush"):
		Music.hush(float(def.hush))
	elif def.has("duck"):
		Music.duck(float(def.duck), st.get_length() / p.pitch_scale)
	elif def.has("unhush"):
		Music.unhush()

# gems and coins: each quick pickup a little higher than the last (resets after a pause)
static func play_rising(name: String, step: float = 0.04, reset_ms: int = 700, max_steps: int = 12) -> void:
	var now := Time.get_ticks_msec()
	var s: Array = _streak.get(name, [0, 0])
	var n: int = 0 if now - int(s[1]) > reset_ms else mini(int(s[0]) + 1, max_steps)
	_streak[name] = [n, now]
	play(name, 1.0 + step * n)

# ----------------------------------------------------------------- the pool

static func _ready() -> bool:
	if _pool != null and is_instance_valid(_pool):
		return _pool.is_inside_tree()
	var loop := Engine.get_main_loop()
	if not (loop is SceneTree):
		return false
	var root: Node = (loop as SceneTree).root
	if root == null:
		return false
	_pool = Pool.new()
	_pool.name = "SfxPool"
	_players = []
	_prio = []
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		_pool.add_child(p)
		_players.append(p)
		_prio.append(0)
	_limiter()
	root.add_child.call_deferred(_pool)
	return false   # the first call only builds the pool; the next sound plays

# one safety net on the Master bus: when a blast, a kill and ten shots land in the same instant
# the sum is pressed down smoothly instead of clipping
static func _limiter() -> void:
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, i) is AudioEffectHardLimiter:
			return
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	lim.pre_gain_db = 0.0
	lim.release = 0.12
	AudioServer.add_bus_effect(0, lim)

# a free player; if all are busy, the one carrying the least important sound that is furthest
# along, and never one that matters more than the newcomer (a shot cannot cut off the win sting)
static func _free_player(rank: int) -> int:
	var pick := -1
	var pick_rank := 99
	var pick_pos := -1.0
	for i in _players.size():
		var p: AudioStreamPlayer = _players[i]
		if not p.playing:
			return i
		var r: int = int(_prio[i])
		if r > rank:
			continue
		var pos: float = p.get_playback_position()
		if r < pick_rank or (r == pick_rank and pos > pick_pos):
			pick = i
			pick_rank = r
			pick_pos = pos
	return pick

# ----------------------------------------------------------------- synthesis

static func _stream(name: String) -> AudioStream:
	if _pool == null or not is_instance_valid(_pool):
		return null
	_lock.lock()
	var st: AudioStream = _cache.get(name)
	_lock.unlock()
	if st != null:
		return st
	st = _make(name)   # not warmed yet (the first seconds after the game opens): build it now
	_lock.lock()
	_cache[name] = st
	_lock.unlock()
	return st

static func _make(name: String) -> AudioStream:
	for ext in ["ogg", "wav"]:
		var path := "res://sfx/%s.%s" % [name, ext]
		if ResourceLoader.exists(path):
			return load(path)
	return build(name)

# One sound, built and cleaned: the layers summed, slow drift filtered out, short fades at both
# ends, brought to its role s loudness (measured as a phone speaker plays it) under the ceiling.
static func build(name: String) -> AudioStreamWAV:
	var def: Dictionary = DEFS[name]
	var mix := _layers(def.layers)
	var n: int = mix.size()
	# slow drift out: a one-pole high-pass at about 30 Hz (a DC offset would thump at both ends)
	var px := 0.0
	var py := 0.0
	for i in n:
		var x: float = mix[i]
		py = 0.9915 * (py + x - px)
		px = x
		mix[i] = py
	# fades: raised-cosine, 3 ms in and 6 ms out
	var fi: int = mini(int(FADE_IN * RATE), n / 2)
	var fo: int = mini(int(FADE_OUT * RATE), n / 2)
	for i in fi:
		mix[i] *= 0.5 - 0.5 * cos(PI * float(i) / float(fi))
	for i in fo:
		mix[n - 1 - i] *= 0.5 - 0.5 * cos(PI * float(i) / float(fo))
	# loudness: the loudest 50 ms of what is left above about 300 Hz, set to the role s level
	var role: Array = ROLE_DB.get(String(def.get("role", "ui")), ROLE_DB["ui"])
	var target: float = db_to_linear(float(role[0]) + float(def.get("trim", 0.0)))
	var loud: float = phone_loudness(mix)
	var peak := 0.0001
	for i in n:
		peak = maxf(peak, absf(mix[i]))
	var gain: float = minf(target / maxf(loud, 0.00001), CEIL / peak)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, int(clampf(mix[i] * gain, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav

# the loudest 50 ms (RMS, linear) after a one-pole high-pass at 300 Hz: roughly what a small
# speaker gives back. Shared with tools/dev/sfx_probe.gd.
static func phone_loudness(s: PackedFloat32Array, rate: int = RATE) -> float:
	var n: int = s.size()
	if n < 2:
		return 0.0
	var rc: float = 1.0 / (TAU * 300.0)
	var a: float = rc / (rc + 1.0 / float(rate))
	var w: int = mini(int(0.05 * rate), n)
	var sq := PackedFloat32Array()
	sq.resize(n)
	var px := 0.0
	var py := 0.0
	for i in n:
		var x: float = s[i]
		py = a * (py + x - px)
		px = x
		sq[i] = py * py
	var acc := 0.0
	var best := 0.0
	for i in n:
		acc += sq[i]
		if i >= w:
			acc -= sq[i - w]
		if i >= w - 1:
			best = maxf(best, acc)
	return sqrt(maxf(best, 0.0) / float(w))

static func _layers(layers: Array) -> PackedFloat32Array:
	var total := 0.0
	for l in layers:
		total = maxf(total, float(l.get("delay", 0.0)) + float(l.t))
	var n := int(ceil(total * RATE)) + 1
	var mix := PackedFloat32Array()
	mix.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	for l in layers:
		var start := int(float(l.get("delay", 0.0)) * RATE)
		var len := int(float(l.t) * RATE)
		var att := maxf(1.0, float(l.get("a", 0.003)) * RATE)
		var f0 := float(l.get("f", 0.0))
		var f1 := float(l.get("f2", f0))
		var vol := float(l.vol)
		var kind: int = ["sine", "tri", "square", "saw", "noise"].find(String(l.wave))
		var bend := float(l.get("bend", 1.0))
		var dec := float(l.get("dec", 2.0))
		var lp0 := float(l.get("lp", 0.4 if kind == 4 else (0.5 if kind >= 2 else 1.0)))
		var lp1 := float(l.get("lp2", lp0))
		var hp: bool = bool(l.get("hp", false))
		var h2 := float(l.get("h2", 0.0))
		var h3 := float(l.get("h3", 0.0))
		var vib := float(l.get("vib", 0.0))
		var vibd := float(l.get("vibd", 0.0))
		var trem := float(l.get("trem", 0.0))
		var ph := 0.0
		var last := 0.0
		var inv := 1.0 / float(maxi(len, 1))
		for i in len:
			var u := float(i) * inv
			var env := minf(float(i) / att, 1.0) * pow(1.0 - u, dec)
			var v := 0.0
			if kind == 4:
				var x := rng.randf_range(-1.0, 1.0)
				if hp:
					last += (x - last) * 0.35
					v = x - last       # what the low-pass leaves out: the top only
				else:
					last += (x - last) * (lp0 + (lp1 - lp0) * u)
					v = last
			else:
				var uu := u if bend == 1.0 else 1.0 - pow(1.0 - u, bend)
				var f := f0 + (f1 - f0) * uu
				if vib > 0.0:
					f *= 1.0 + vibd * sin(TAU * vib * float(i) / RATE)
				ph += TAU * f / RATE
				if ph > TAU:
					ph -= TAU
				match kind:
					0: v = sin(ph)
					1: v = 4.0 * absf(fposmod(ph / TAU + 0.25, 1.0) - 0.5) - 1.0
					2: v = 1.0 if ph < PI else -1.0
					3: v = 2.0 * (ph / TAU) - 1.0
				if h2 > 0.0:
					v += h2 * sin(2.0 * ph)
				if h3 > 0.0:
					v += h3 * sin(3.0 * ph)
				if lp0 < 1.0:
					last += (v - last) * (lp0 + (lp1 - lp0) * u)
					v = last
			if trem > 0.0:
				env *= 0.55 + 0.45 * sin(TAU * trem * float(i) / RATE)
			var k := start + i
			if k < n:
				mix[k] += v * env * vol
	return mix

# The node that holds the players. It warms the cache on a helper thread (a sound built in the
# middle of a fight is a stutter), and on shutdown it stops the players and drops the streams,
# or a headless run reports the playbacks as leaked at exit.
class Pool extends Node:
	var _task := -1
	var _stop := false
	func _ready() -> void:
		if DisplayServer.get_name() != "headless":   # (tests and sims build only what they play)
			_task = WorkerThreadPool.add_task(_warm, false, "Sfx warm-up")
	func _warm() -> void:
		var order: Array = Sfx.WARM_FIRST.duplicate()
		for nm in Sfx.DEFS:
			if not order.has(nm):
				order.append(nm)
		for nm in order:
			if _stop:
				return
			Sfx._lock.lock()
			var have: bool = Sfx._cache.has(nm)
			Sfx._lock.unlock()
			if have:
				continue
			var st: AudioStream = Sfx._make(String(nm))
			Sfx._lock.lock()
			if not _stop and not Sfx._cache.has(nm):
				Sfx._cache[nm] = st
			Sfx._lock.unlock()
	func _exit_tree() -> void:
		_drop()
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			_drop()
	func _drop() -> void:
		_stop = true
		if _task >= 0:
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
		for p in get_children():
			if p is AudioStreamPlayer:
				p.stop()
				p.stream = null
		Sfx._lock.lock()
		Sfx._cache = {}
		Sfx._lock.unlock()
