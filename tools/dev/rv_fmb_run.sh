#!/bin/bash
# One run of tools/dev/rv_fm_drive.gd for the REVIEW of fmb (decision 10.l). Run from the repo root:
#   bash tools/dev/rv_fmb_run.sh <width> <height> <tag> "<plan>"     (RW_FRESH / RW_SAVE / RW_PATCH / RW_SPEED / RW_FILM from the environment)
# Writes its own override.cfg (save folder skybound_sim_rvfmb + the window size); pictures in captures_review/rv_fmb/.
# With neither RW_SAVE nor RW_FRESH the save of the last run is used ("the game was closed and opened again").
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
sed 's/skybound_sim/skybound_sim_rvfmb/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$1" "$2" >> override.cfg
RW_TAG="$3" RW_OUT="captures_review/rv_fmb/$3" RW_PLAN="$4" "$G" --path . --script res://tools/dev/rv_fm_drive.gd 2>&1 | grep -a "^RW\|SCRIPT ERROR\|ERROR: .*gd" | sed 's/ seen_new=.*gift_box=[-0-9]*//' | head -${RW_LINES:-60}
