#!/bin/sh
# Before / after sheets from the two picture sets of tools/dev/shots2_all.sh (left = before, right = after), into
# captures_review/shots2/sheets/. Usage: sh tools/dev/shots2_sheets.sh
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
B=captures_review/shots2/before
A=captures_review/shots2/after
S=captures_review/shots2/sheets
mkdir -p $S
pair() {   # name, folder, crop "x y w h scale"
	CROP="$S/$4_$2_$1.png $3 $B/$2/$1.png $A/$2/$1.png" "$G" --headless --path . --script res://tools/dev/crop.gd 2>&1 | grep -i "error"
}
for n in row_dark row_ice; do
	pair $n w864 "0 330 864 420 1.0" shots
	pair $n w864 "0 1100 864 420 1.0" shots_low
	pair $n w480 "0 200 480 260 2.0" shots
done
for n in s08_3_f8233_n5 s10_mother_2_f8362_n5 s10_poison_1_f8808_n1 s16_1_f630_n4 s27_2_f1610_n7 s35_2_f3859_n6 s35_4_f4348_n7 s47_3_f4392_n12 s58_1_f3430_n14 s58_2_f4675_n12 s05_spines_1_f4958_n3; do
	pair $n w864 "0 180 864 1400 0.75" fight
	pair $n w480 "0 100 480 800 1.0" fight
done
for t in hive hive_reduced hive_saver ice; do
	for f in rear_92 exhale_01 exhale_05 exhale_10 exhale_16 exhale_28 midsky near_hero; do
		pair ${t}_$f wall864 "0 200 864 1300 0.7" wall
	done
	pair ${t}_midsky wall480 "0 100 480 800 1.0" wall
done
