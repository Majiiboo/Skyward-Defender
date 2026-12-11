#!/bin/bash
# w2_end: the seeded fight traces of stages 3 and 12 (two base loadouts each), into $1 (a folder). Run before and after
# a change that must not touch the fight: `diff -r before after` must print nothing. Needs override.cfg (a test save).
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="$1"; mkdir -p "$OUT"
for st in 3 12; do
	for base in "shield_gen,repair_bay,armory,hangar" "shield_gen,medbay,plating,radar"; do
		tag="${st}_$(echo "$base" | tr ',' '-')"
		FT_SU=$((st+10)) FT_STAGE=$st FT_FRAMES=${FRAMES:-3600} FT_SEED=1 "$G" --headless --path . --script res://tools/dev/rv_fight_trace.gd 2>&1 | grep "^FT" > "$OUT/rv_$tag.txt"
		FT_BASE=$base FT_SU=$((st+10)) FT_STAGE=$st FT_FRAMES=${FRAMES:-3600} FT_SEED=1 "$G" --headless --path . --script res://tools/dev/w2_end_trace.gd 2>&1 | grep "^FT" > "$OUT/base_$tag.txt"
	done
done
