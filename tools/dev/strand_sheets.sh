#!/bin/sh
# Before / after sheets from the two picture sets of tools/dev/strand_all.sh (left = before: her 5 Dec band; right =
# after: her clean vine strand), into captures_review/strand/sheets/. Usage: sh tools/dev/strand_sheets.sh
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
K="${STRAND_KEY:-strand}"
B=captures_review/$K/before
A=captures_review/$K/after
S=captures_review/$K/sheets
mkdir -p $S
pair() {   # name, folder, crop "x y w h scale", sheet prefix
	[ -f "$B/$2/$1.png" ] && [ -f "$A/$2/$1.png" ] || { echo "missing $2/$1"; return; }
	CROP="$S/$4_$2_$1.png $3 $B/$2/$1.png $A/$2/$1.png" "$G" --headless --path . --script res://tools/dev/crop.gd 2>&1 | grep -i "error"
}
# the breath (the wall is born about 290 units down the field), mid-sky, near the hero
for t in hive hive_reduced hive_saver ice; do
	for f in exhale_01 exhale_05 exhale_10 exhale_16 exhale_22 exhale_28 exhale_40; do
		pair ${t}_$f w864 "0 400 864 320 1.0" exhale
		pair ${t}_$f w480 "0 250 480 200 1.8" exhale
	done
	pair ${t}_midsky w864 "0 180 864 1400 0.7" wall
	pair ${t}_near_hero w864 "0 180 864 1400 0.7" wall
	pair ${t}_midsky w480 "0 100 480 800 1.0" wall
	pair ${t}_near_hero w480 "0 100 480 800 1.0" wall
	# the gap, close up (the mid-sky frame: the wall is about 540 px down the 480-wide picture)
	pair ${t}_midsky w864 "0 800 864 200 1.0" gap
	pair ${t}_midsky w480 "0 480 480 120 1.8" gap
done
pair hive_low_midsky w864 "0 180 864 1400 0.7" wall
pair hive_low_near_hero w864 "0 180 864 1400 0.7" wall
pair hive_low_near_hero w480 "0 100 480 800 1.0" wall
