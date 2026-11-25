#!/usr/bin/env bash
# GOOGLE PLAY SCREENSHOTS, remade in one command: real captures of the real game, 1080 x 1920.
#
# HOW TO RUN (Git Bash, from anywhere):
#     bash tools/dev/store_shots.sh store_listing/screenshots
# It writes 01_fight.png ... 08_weapon.png into the folder you name (about three minutes).
# A game window opens and closes eight times while it works: leave it alone.
#
# Only some of them:     bash tools/dev/store_shots.sh some/folder fight boss
#   names: fight boss cards heroes base home campaign weapon   (and the spare one: modes)
# Spare frames to choose from by eye (fight and boss): put SHOT_ALTS=3 in front; they land in
#   <folder>/alternates. Other try-out switches are listed at the top of store_shots.gd.
# Another Godot:         GODOT=/path/to/godot_console.exe bash tools/dev/store_shots.sh ...
#
# WHAT IT USES: tools/dev/store_shots.gd (opens each screen and takes the picture) and
# tools/dev/store_shots_save.json (the made-up player in the pictures; edit it to change levels,
# heroes, coins). Which stage, hero and cards each picture shows is the SHOTS table in the .gd.
#
# YOUR REAL SAVE IS NEVER TOUCHED: while it runs, an override.cfg next to project.godot sends the
# game to its own save folder (skybound_store_shots). The script writes that file and removes it
# again, and refuses to start if an override.cfg is already there (someone else's test may be
# running: wait for it, or delete the file if it was left behind).
set -u
cd "$(dirname "$0")/../.." || exit 1

OUT="${1:-}"
if [ -z "$OUT" ]; then
	echo "usage: bash tools/dev/store_shots.sh <folder for the pictures> [fight boss cards heroes base home campaign weapon modes]"
	exit 2
fi
shift
WANT=" $* "

GODOT="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
if [ ! -f "$GODOT" ]; then
	echo "Godot not found at $GODOT  (set GODOT=/path/to/the/console/exe)"
	exit 1
fi
if [ -e override.cfg ]; then
	echo "override.cfg already exists next to project.godot: not starting."
	echo "Another test may be running. If it is a leftover, delete it and run this again."
	exit 1
fi

mkdir -p "$OUT" || exit 1
OUT_ABS="$(cd "$OUT" && pwd)"
if command -v cygpath >/dev/null 2>&1; then
	OUT_ABS="$(cygpath -m "$OUT_ABS")"   # Godot on Windows wants C:/... not /c/...
fi
LOG="$(mktemp)"
trap 'rm -f override.cfg "$LOG"' EXIT

# the separate save folder, and a plain window (the script sizes it to 1080 x 1920 itself)
printf '%s\n' \
	'[application]' \
	'config/use_custom_user_dir=true' \
	'config/custom_user_dir_name="skybound_store_shots"' \
	'[display]' \
	'window/size/mode=0' \
	'window/size/window_width_override=540' \
	'window/size/window_height_override=960' > override.cfg

if [ ! -d .godot ]; then
	echo "== first run in this folder: importing the art (a minute or two)"
	"$GODOT" --headless --import --path . > /dev/null 2>&1
fi

# file name : what store_shots.gd calls it
ALL="01_fight:fight 02_boss:boss 03_power_cards:cards 04_heroes:heroes 05_base:base 06_home:home 07_campaign:campaign 08_weapon:weapon"
if [ "$WANT" != "  " ]; then
	for w in $WANT; do
		case " fight boss cards heroes base home campaign weapon modes " in
			*" $w "*) ;;
			*) echo "unknown picture: $w"; exit 2 ;;
		esac
	done
	case "$WANT" in *" modes "*) ALL="$ALL modes:modes" ;; esac
fi

failed=""
for pair in $ALL; do
	name="${pair%%:*}"
	shot="${pair##*:}"
	if [ "$WANT" != "  " ]; then
		case "$WANT" in *" $shot "*) ;; *) continue ;; esac
	fi
	echo "== $name"
	rm -f "$OUT_ABS/$name.png"
	SHOT="$shot" SHOT_NAME="$name" SHOT_OUT="$OUT_ABS" "$GODOT" --path . --fixed-fps 30 --disable-vsync \
		--script res://tools/dev/store_shots.gd > "$LOG" 2>&1
	code=$?
	grep "store_shots:" "$LOG"
	if grep -q "SCRIPT ERROR" "$LOG"; then
		echo "   a script error was printed while taking $name:"
		grep -A 3 "SCRIPT ERROR" "$LOG" | head -12
		failed="$failed $name"
	elif [ $code -ne 0 ] || [ ! -s "$OUT_ABS/$name.png" ]; then
		echo "   $name was NOT made (exit code $code)"
		failed="$failed $name"
	fi
done

if [ -n "$failed" ]; then
	echo "NOT DONE:$failed"
	exit 1
fi
echo "Done. Pictures are in $OUT_ABS  (look at every one before you upload it)"
