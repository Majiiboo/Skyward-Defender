#!/usr/bin/env bash
# One review picture of a menu page, 480 x 960, into captures_review/w2_polish/<name>.png (REVIEW-w2_polish.md).
#   CAP_SCENE=res://research_page.tscn CAP_CALL=_dbg_bonuses bash tools/dev/w2_polish_shot.sh bonus_rich rich [frames]
# <early|rich|path to a save json>; every CAP_* switch of tools/dev/capture.gd passes through. Run from the project root.
# It writes its own override.cfg (a separate save folder) and removes it again.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
name="$1"; sv="$2"; qa="${3:-70}"
case "$sv" in early) S=tools/dev/save_pn_home_early.json;; rich) S=tools/dev/save_rich.json;; *) S="$sv";; esac
mkdir -p out captures_review/w2_polish
sed 's/skybound_sim/skybound_sim_w2_polish/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
rm -f out/w2p_*.png out/w2p_*.wav
CAP_SAVE="$S" "$G" --path . --script res://tools/dev/capture.gd --write-movie out/w2p_.png --quit-after "$qa" > out/w2p_log.txt 2>&1
last=$(ls out/w2p_*.png 2>/dev/null | tail -1)
if [ -n "$last" ]; then cp "$last" "captures_review/w2_polish/${name}.png"; echo "ok $name"; else echo "FAIL $name"; tail -5 out/w2p_log.txt; fi
grep -E "SCRIPT ERROR|ERROR:" out/w2p_log.txt | grep -v "Inter-Variable\|inter_text" | head -5
rm -f out/w2p_*.png out/w2p_*.wav override.cfg
