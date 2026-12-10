#!/bin/sh
# One run of tools/dev/pn_fight_phase.gd in its own save folder (REVIEW-pn_fight.md). From the project folder:
#   sh tools/dev/pn_fight_phase.sh <out folder> <480|864> VAR=value ...
#   e.g. sh tools/dev/pn_fight_phase.sh captures_review/pn_fight/phase_after 864 PN_STAGE=5 PN_TAG=s05
#   trace only (no pictures): ... 480 PN_PICS=0 PN_SEED=2
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="$1"; W="$2"; shift 2
RES="480x1040"
[ "$W" = "864" ] && RES="864x1872"
sed "s/skybound_sim/skybound_sim_pn_fight/" tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=1040\nwindow/size/mode=0\nwindow/vsync/vsync_mode=0\n' >> override.cfg
env PN_OUT="$OUT" "$@" "$G" --path . --resolution "$RES" --script res://tools/dev/pn_fight_phase.gd 2>&1 | grep -E "picture:|ERROR|error|fight ended|SCRIPT"
rm -f override.cfg
