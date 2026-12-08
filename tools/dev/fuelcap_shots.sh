#!/usr/bin/env bash
# THE DEVICE PASS of REVIEW-fuelcap.md: the pages whose touch areas changed, at 480x800, 960 and 1100 (capture.gd,
# the rich test save), last frame kept as captures_review/fuelcap/<page>_<h>.png. Run from the project folder:
#   bash tools/dev/fuelcap_shots.sh            (it writes and removes its own override.cfg)
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT=captures_review/fuelcap
mkdir -p "$OUT/tmp"
shot() {   # name h scene [env...]
	local name="$1" h="$2" scene="$3"
	shift 3
	sed 's/skybound_sim/skybound_sim_fuelcap/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$h" >> override.cfg
	rm -f "$OUT"/tmp/*.png
	env CAP_SCENE="$scene" CAP_SAVE=tools/dev/save_rich.json "$@" timeout 120 "$G" --path . --script res://tools/dev/capture.gd \
		--write-movie "$OUT/tmp/f.png" --quit-after 90 > /dev/null 2>&1
	local last
	last=$(ls "$OUT"/tmp/f*.png 2>/dev/null | sort | tail -1)
	if [ -n "$last" ]; then
		mv "$last" "$OUT/${name}_${h}.png"
		echo "shot ${name}_${h}"
	else
		echo "NO SHOT ${name}_${h}"
	fi
	rm -f override.cfg
}
for h in ${HS:-800 960 1100}; do
	shot heroes "$h" res://gear.tscn CAP_PAGE=0
	shot base "$h" res://gear.tscn CAP_PAGE=1
	shot forge_tab "$h" res://gear.tscn CAP_PAGE=3
	shot forge "$h" res://forge.tscn
	shot forge_refine "$h" res://forge.tscn CAP_SCROLL=700
	shot settings "$h" res://settings.tscn
	shot research "$h" res://research_page.tscn
	shot star "$h" res://star_chart.tscn
	shot supplies "$h" res://store.tscn CAP_META=store_tab=2
	shot looks "$h" res://store.tscn CAP_META=store_tab=3
	shot horde "$h" res://modes.tscn "CAP_CALL=_dbg_page|horde"
	shot mission "$h" res://modes.tscn "CAP_CALL=_dbg_page|mission"
	shot expedition "$h" res://run_map.tscn
	shot campaign "$h" res://stage_map.tscn
done
rm -rf "$OUT/tmp"
