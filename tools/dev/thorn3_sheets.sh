#!/bin/sh
# Before / after sheets from the two picture sets of tools/dev/thorn3_all.sh and thorn3_bar.sh (left = before,
# right = after), into captures_review/thorn3/sheets/. Usage: sh tools/dev/thorn3_sheets.sh
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
B=captures_review/thorn3/before
A=captures_review/thorn3/after
S=captures_review/thorn3/sheets
mkdir -p $S
pair() {   # name, folder, crop "x y w h scale", sheet prefix
	[ -f "$B/$2/$1.png" ] && [ -f "$A/$2/$1.png" ] || { echo "missing $2/$1"; return; }
	CROP="$S/$4_$2_$1.png $3 $B/$2/$1.png $A/$2/$1.png" "$G" --headless --path . --script res://tools/dev/crop.gd 2>&1 | grep -i "error"
}
# the spine: the staged row of every shot, a fan in the air, real fights
for n in row_hive row_ice; do
	pair $n w864 "0 330 864 420 1.0" spine
	pair $n w480 "0 200 480 260 2.0" spine
done
for n in hive_fan_a hive_fan_b ice_fan_a ice_fan_b; do
	pair $n w864 "0 380 864 900 0.9" spine
	pair $n w480 "0 200 480 560 1.5" spine
done
for f in $(ls $A/w480 | grep "^s05_spines" | sed 's/\.png$//'); do
	pair $f w864 "0 180 864 1400 0.75" fight
	pair $f w480 "0 100 480 800 1.0" fight
done
# the wall
for t in hive hive_reduced hive_saver ice hive_low; do
	for f in rear_92 exhale_01 exhale_05 exhale_10 exhale_16 exhale_22 exhale_28 exhale_40 midsky near_hero; do
		pair ${t}_$f w864 "0 200 864 1400 0.7" wall
	done
	pair ${t}_midsky w480 "0 100 480 800 1.0" wall
	pair ${t}_near_hero w480 "0 100 480 800 1.0" wall
done
# the gap, close up (the mid-sky frame: the wall is 404 units down the 480-wide field)
pair hive_midsky w864 "0 820 864 300 1.0" gap
pair ice_midsky w864 "0 820 864 300 1.0" gap
pair hive_reduced_midsky w864 "0 820 864 300 1.0" gap
pair hive_saver_midsky w864 "0 820 864 300 1.0" gap
pair hive_midsky w480 "0 440 480 180 2.0" gap
pair ice_midsky w480 "0 440 480 180 2.0" gap
# the bottom bar with Battle open (matte = the bar the game ships; crystal = the old bar behind NavDock.MATTE false)
pair home bar "0 840 480 120 2.0" bar
pair home_crystal bar "0 840 480 120 2.0" bar
pair quests_tab bar "0 0 480 200 2.0" quests
