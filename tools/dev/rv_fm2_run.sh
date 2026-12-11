#!/bin/bash
# Review 2 of the first minutes: one run of tools/dev/rv_fm_drive.gd in save folder skybound_sim_rv_fm2, pictures in
# captures_review/rv_fm2/.   bash tools/dev/rv_fm2_run.sh <width> <height> <tag> "<plan>"   (RW_* from the environment)
# The film of a brand-new save from the title screen (about 4 minutes, real speed): bash tools/dev/rv_fm2_film.sh
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
sed 's/skybound_sim/skybound_sim_rv_fm2/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$1" "$2" >> override.cfg
mkdir -p "captures_review/rv_fm2/$(dirname "$3")"
RW_TAG="$3" RW_OUT="captures_review/rv_fm2/$3" RW_PLAN="$4" "$G" --path . --script res://tools/dev/rv_fm_drive.gd 2>&1 | grep -a "^RW" | head -${RW_LINES:-80}
