#!/bin/bash
# One run of tools/dev/rv_fm_drive.gd (the fmb build, decision 10.l; copied from rv_fm_run.sh). Run from the repo root:
#   bash tools/dev/fmb_run.sh <width> <height> <tag> "<plan>"        (RW_FRESH / RW_SAVE / RW_PATCH / RW_SPEED from the environment)
# Writes its own override.cfg (save folder skybound_sim_fmb + the window size) and prints the tool's "RW" lines.
# (Godot's "Parse Error: Failed [x.tscn]" / "Could not preload" lines at the end of a run are Home's background
# loading of the other pages cut short by the tool's quit; they are not printed.)
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
sed 's/skybound_sim/skybound_sim_fmb/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$1" "$2" >> override.cfg
RW_TAG="$3" RW_OUT="captures_review/fmb/$3" RW_PLAN="$4" "$G" --path . --script res://tools/dev/rv_fm_drive.gd 2>&1 | grep -a "^RW" | head -${RW_LINES:-60}
