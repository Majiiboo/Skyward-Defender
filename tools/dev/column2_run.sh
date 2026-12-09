#!/bin/bash
# Runs Godot in this checkout with its own save folder (skybound_sim_column2), never the real save.
#   bash tools/dev/column2_run.sh head <godot args...>          headless, no [display] block (smoke, probes)
#   bash tools/dev/column2_run.sh win <height> <godot args...>  a real 480 x <height> window (captures)
#   COL2_DIR=skybound_sim_column2_modes bash tools/dev/column2_run.sh head ...   another save folder
cd "$(dirname "$0")/../.." || exit 1
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
[ -e override.cfg ] && { echo "override.cfg is already there: another run?"; exit 1; }
mode="$1"; shift
sed "s/skybound_sim/${COL2_DIR:-skybound_sim_column2}/" tools/sim_override.cfg > override.cfg
if [ "$mode" = "headwin" ]; then   # headless, but laid out as a 480 x <height> screen (tools/dev/touch_audit.gd)
	h="$1"; shift
	printf '
[display]
window/size/viewport_width=480
window/size/viewport_height=%s
' "$h" >> override.cfg
	"$G" --headless --path . "$@" 2>&1
elif [ "$mode" = "win" ]; then
	h="$1"; shift
	printf '\n[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$h" >> override.cfg
	"$G" --path . "$@" 2>&1
else
	"$G" --headless --path . "$@" 2>&1
fi
rc=$?
rm -f override.cfg
exit $rc
