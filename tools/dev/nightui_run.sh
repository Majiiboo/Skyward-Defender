#!/bin/bash
# One run of tools/dev/rv_fm_drive.gd for the nightui build (Luna's socket ring + core standby light), copied from fmb_run.sh:
#   bash tools/dev/nightui_run.sh <width> <height> <tag> "<plan>"   (RW_SAVE / RW_PATCH / RW_SCENE from the environment)
# Own save folder skybound_sim_nightui; pictures in captures_review/nightui/<tag>_*.png. Delete override.cfg afterwards.
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
sed 's/skybound_sim/skybound_sim_nightui/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=%s\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$1" "$2" >> override.cfg
mkdir -p captures_review/nightui
RW_TAG="$3" RW_OUT="captures_review/nightui/$3" RW_PLAN="$4" "$G" --path . --script res://tools/dev/rv_fm_drive.gd 2>&1 | grep -a "^RW" | head -${RW_LINES:-60}
