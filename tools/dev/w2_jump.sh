#!/usr/bin/env bash
# Runs tools/dev/w2_jump_probe.gd at 480 x 960 with its own save folder; prints the JUMP lines. Run from the project root.
#   bash tools/dev/w2_jump.sh [save folder with early_coins.json and vet.json]
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
D="${1:-$(pwd)/captures_review/w2_polish/saves}"
sed 's/skybound_sim/skybound_sim_w2_polish/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
PAY_DIR="$D" "$G" --path . --script res://tools/dev/w2_jump_probe.gd > out/w2_jump_log.txt 2>&1
rm -f override.cfg
grep -E "^JUMP|SCRIPT ERROR" out/w2_jump_log.txt
