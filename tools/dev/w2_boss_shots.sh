#!/bin/sh
# One set of tools/dev/w2_boss_shots.gd pictures in its own save folder (REVIEW-w2_boss.md). From the project folder:
#   sh tools/dev/w2_boss_shots.sh <out folder> [VAR=value ...]
#   before: sh tools/dev/w2_boss_shots.sh captures_review/w2_boss/before SIM_W2B=0 W2_TAG=before
# W2_STAGES="5 10" picks the stages (default: every boss and mini-boss stage of the campaign)
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="$1"; shift 1
sed "s/skybound_sim/skybound_sim_w2_boss_shots/" tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' >> override.cfg
for S in ${W2_STAGES:-5 10 15 20 25 30 35 40 45 50 55 60}; do
	env W2_OUT="$OUT" W2_STAGE="$S" "$@" "$G" --path . --resolution "480x960" --script res://tools/dev/w2_boss_shots.gd 2>&1 | grep -E "w2_boss|ERROR|SCRIPT"
done
rm -f override.cfg
