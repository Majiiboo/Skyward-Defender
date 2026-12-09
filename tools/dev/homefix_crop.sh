#!/usr/bin/env bash
# a crop of Home pictures side by side, through tools/dev/crop.gd, in the homefix save folder (never the real save):
#   bash tools/dev/homefix_crop.sh out.png x y w h scale in1.png in2.png ...
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
sed 's/skybound_sim/skybound_sim_homefix/' tools/sim_override.cfg > override.cfg
CROP="$*" "$G" --headless --path . --script res://tools/dev/crop.gd > /dev/null 2>&1
rm -f override.cfg
