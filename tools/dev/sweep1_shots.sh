#!/usr/bin/env bash
# THE PICTURES of REVIEW-sweep1.md: the Trophy Wall, the Evolutions tab of the card book, the bottom bar, the Patrol
# page and Home on an early save, through tools/dev/capture.gd with made-up saves. Run from the project folder:
#   OUT=captures_review/sweep1/after bash tools/dev/sweep1_shots.sh      (ONLY="wall_secrets home_s3" HS="960" = a few)
# Its own save folder (skybound_sim_sweep1): the real save is never touched. Writes and removes its own override.cfg.
G="${G:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="${OUT:-captures_review/sweep1/after}"
SV="captures_review/sweep1/saves"
mkdir -p "$OUT/tmp" "$SV"
NOW=$(date +%s)
BUILD=$(sed -n 's/^const BUILD := "\(.*\)".*/\1/p' build_info.gd)
COMMON="\"hints_on\": false, \"sound_on\": false, \"music_on\": false, \"boss_gift\": 2, \"last_seen\": $NOW, \"seen_build\": \"$BUILD\", \"energy_t\": $NOW, \"unlocks_kept\": [], \"unlocks_v\": 2"
save() { printf '{%s, %s}\n' "$COMMON" "$2" > "$SV/$1.json"; }
for s in 2 3 4 5 6 7; do
	save "s$s" "\"coins\": 900, \"crystals\": 60, \"pilot_xp\": 300, \"energy\": 55, \"materials\": {\"key_u\": 1}, \"stage_unlocked\": $s, \"selected_stage\": $s"
done
# Patrol with a full store (17 h away) on a mid-game save
save patrol "\"coins\": 12500, \"crystals\": 300, \"pilot_xp\": 9000, \"energy\": 55, \"heroes\": {\"owned\": [\"rook\", \"sparks\"]}, \"stage_unlocked\": 26, \"selected_stage\": 25, \"patrol\": {\"stage\": 25, \"since\": $((NOW - 60000)), \"stored_s\": 0, \"store\": {}}"
# the veteran's wall (tools/dev/trophy_save.gd), with and without a collection of evolutions; and a new player's
cp tools/dev/save_trophy.json "$SV/vet0.json"
sed '0,/{/s//{"evo_found": {"storm_volley": {"rook": 2, "frost": 1}, "railstorm": {"rook": 1}, "sig_rook": {"rook": 4}}, /' tools/dev/save_trophy.json > "$SV/vet.json"
save fresh "\"stage_unlocked\": 1, \"selected_stage\": 1, \"energy\": 60"

shot() {   # name h scene save quit-after [env...]
	local name="$1" h="$2" scene="$3" sv="$4" q="$5"
	shift 5
	sed 's/skybound_sim/skybound_sim_sweep1/' tools/sim_override.cfg > override.cfg
	printf '[display]\nwindow/size/viewport_width=480\nwindow/size/viewport_height=%s\nwindow/size/mode=0\n' "$h" >> override.cfg
	rm -f "$OUT"/tmp/*.png
	env CAP_SCENE="$scene" CAP_SAVE="$SV/$sv.json" "$@" timeout 150 "$G" --path . --script res://tools/dev/capture.gd \
		--write-movie "$OUT/tmp/f.png" --quit-after "$q" > "$OUT/tmp/log.txt" 2>&1
	local last
	last=$(ls "$OUT"/tmp/f*.png 2>/dev/null | sort | tail -1)
	if [ -n "$last" ]; then
		mv "$last" "$OUT/${name}_${h}.png"
		echo "shot ${name}_${h}"
	else
		echo "NO SHOT ${name}_${h}"; tail -5 "$OUT/tmp/log.txt"
	fi
	rm -f override.cfg
}
want() { [ -z "$ONLY" ] || [[ " $ONLY " == *" $1 "* ]]; }
for h in ${HS:-960 800}; do
	want wall_battle && shot wall_battle "$h" res://trophy_wall.tscn vet 90
	want wall_secrets && shot wall_secrets "$h" res://trophy_wall.tscn vet 90 "CAP_META=trophy_shelf=4"
	want wall_fresh && shot wall_fresh "$h" res://trophy_wall.tscn fresh 90
	want wall_secret_sheet && shot wall_secret_sheet "$h" res://trophy_wall.tscn vet 110 "CAP_META=trophy_shelf=4" "CAP_CALL=_dbg_trophy|thread" "CAP_AT=40"
	want wall_trophy_sheet && shot wall_trophy_sheet "$h" res://trophy_wall.tscn vet 110 "CAP_CALL=_dbg_trophy|t_veteran" "CAP_AT=40"
	want evo_tab && shot evo_tab "$h" res://gear.tscn vet 120 "CAP_CALL=_dbg_cards_page|rook|6" "CAP_AT=40"
	want evo_tab0 && shot evo_tab0 "$h" res://gear.tscn vet0 120 "CAP_CALL=_dbg_cards_page|rook|6" "CAP_AT=40"
	want evo_sheet && shot evo_sheet "$h" res://gear.tscn vet 130 "CAP_CALL=_dbg_cards_page|rook|6|storm_volley|99" "CAP_AT=40"
	want evo_sheet_hid && shot evo_sheet_hid "$h" res://gear.tscn vet 130 "CAP_CALL=_dbg_cards_page|rook|6|flak_wall|99" "CAP_AT=40"
	want cards_tab && shot cards_tab "$h" res://gear.tscn vet 120 "CAP_CALL=_dbg_cards_page|rook|0" "CAP_AT=40"
	want nav_home && shot nav_home "$h" res://hub.tscn patrol 90
	for t in NavStore NavGear NavModes NavQuests; do
		want "nav_$t" && shot "nav_$t" "$h" res://hub.tscn patrol 130 "CAP_META=hub_tab=$t"
	done
	want patrol_full && shot patrol_full "$h" res://patrol_page.tscn patrol 90
	for s in 2 3 4 5 6 7; do
		want "home_s$s" && shot "home_s$s" "$h" res://hub.tscn "s$s" 90
	done
done
rm -rf "$OUT/tmp"
