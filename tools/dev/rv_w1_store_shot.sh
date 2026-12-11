#!/usr/bin/env bash
# One review picture for REVIEW-w1_store.md "Review", Reduce motion on, into captures_review/rv_w1_store/<name>_<w>.png
#   CAP_SCENE=res://hub.tscn CAP_META="hub_tab=NavStore,store_tab=1" bash tools/dev/rv_w1_store_shot.sh <name> <early|rich|save.json> <480|864> [frames]
# 480 = the page as capture.gd films it; 864 = the same 480 x 960 page at a phone's sharpness (864 x 1728 pixels, the
# window's own picture: tools/dev/rv_cap_sharp.gd). Own save folder; removes its override.cfg.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
name="$1"; sv="$2"; W="${3:-480}"; qa="${4:-110}"
case "$sv" in early) S=tools/dev/save_pn_home_early.json;; rich) S=tools/dev/save_rich.json;; *) S="$sv";; esac
mkdir -p out captures_review/rv_w1_store
sed '0,/{/s/{/{"reduce_motion": true, /' "$S" > out/rv_w1s_save.json
sed 's/skybound_sim/skybound_sim_rv_w1_store_cap/' tools/sim_override.cfg > override.cfg
printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=960\nwindow/size/mode=0\n' >> override.cfg
OUTP="captures_review/rv_w1_store/${name}_${W}.png"
rm -f out/rvw_*.png out/rvw_*.wav "$OUTP"
if [ "$W" = "864" ]; then
	CAP_SAVE=out/rv_w1s_save.json RV_OUT="$OUTP" RV_FRAMES="$qa" "$G" --path . --resolution 864x1728 --script res://tools/dev/rv_cap_sharp.gd > out/rvw_log.txt 2>&1
else
	CAP_SAVE=out/rv_w1s_save.json "$G" --path . --script res://tools/dev/capture.gd --write-movie out/rvw_.png --quit-after "$qa" > out/rvw_log.txt 2>&1
	last=$(ls out/rvw_*.png 2>/dev/null | tail -1)
	[ -n "$last" ] && cp "$last" "$OUTP"
fi
if [ -f "$OUTP" ]; then echo "ok ${name}_${W}"; else echo "FAIL $name"; tail -5 out/rvw_log.txt; fi
grep -E "SCRIPT ERROR|ERROR:" out/rvw_log.txt | grep -v "resources still" | head -5
rm -f out/rvw_*.png out/rvw_*.wav override.cfg
