#!/bin/sh
# q_boss: one sheet of the twelve bosses from a q_boss_shots folder.  sh tools/dev/q_boss_sheet.sh <folder> <what: full|sig0|sig1|mark|angry> [y] [h]
# (override.cfg must be there: any Godot run in this project needs its own save folder)
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
D="$1"; W="$2"; Y="${3:-90}"; H="${4:-330}"
F=""
for s in 05 10 15 20 25 30 35 40 45 50 55 60; do F="$F $D/s${s}_$W.png"; done
QS="${D}_$W.png 4 0 $Y 480 $H 0.75$F" timeout 100 "$G" --headless --path . --script res://tools/dev/q_boss_sheet.gd 2>&1 | grep -E "q_boss_sheet|SCRIPT ERROR"
