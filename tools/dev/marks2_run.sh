#!/bin/bash
# Runs Godot in this checkout with its own save folder (skybound_sim_marks2), never the real save (REVIEW-marks2.md).
#   bash tools/dev/marks2_run.sh head <godot args...>          headless (smoke)
#   bash tools/dev/marks2_run.sh win <height> <godot args...>  a real 480 x <height> window (captures)
#   M2_DIR=skybound_sim_marks2_modes bash tools/dev/marks2_run.sh head ...   another save folder
cd "$(dirname "$0")/../.." || exit 1
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
[ -e override.cfg ] && { echo "override.cfg is already there: another run?"; exit 1; }
mode="$1"; shift
sed "s/skybound_sim/${M2_DIR:-skybound_sim_marks2}/" tools/sim_override.cfg > override.cfg
if [ "$mode" = "win" ]; then
	h="$1"; shift
	printf '\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$h" >> override.cfg
	"$G" --path . "$@" 2>&1
else
	"$G" --headless --path . "$@" 2>&1
fi
rc=$?
rm -f override.cfg
exit $rc
