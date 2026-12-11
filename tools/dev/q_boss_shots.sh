#!/bin/sh
# One set of tools/dev/q_boss_shots.gd pictures in its own save folder (REVIEW-q_boss.md). From the project folder:
#   sh tools/dev/q_boss_shots.sh <out folder> <960|854> [VAR=value ...]
#   before: sh tools/dev/q_boss_shots.sh captures_review/q_boss/before_960 960 SIM_BOSS_LOW=0 SIM_QUEEN_WARN=0.45
# QB_STAGES="5 10 15" picks the stages (default: every boss and mini-boss stage of the campaign)
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="$1"; H="$2"; shift 2
sed "s/skybound_sim/skybound_sim_q_boss_shots/" tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' "$H" >> override.cfg
for S in ${QB_STAGES:-5 10 15 20 25 30 35 40 45 50 55 60}; do
	env QB_OUT="$OUT" QB_STAGE="$S" "$@" "$G" --path . --resolution "480x$H" --script res://tools/dev/q_boss_shots.gd 2>&1 | grep -E "q_boss|ERROR|SCRIPT"
done
rm -f override.cfg
