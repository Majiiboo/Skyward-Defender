#!/bin/bash
# THE COMBAT BASELINE (COMBAT-PLAN.md Pass 0; results and how to read them: COMBAT-BASELINE.md).
# Every later combat pass re-runs exactly this and compares its tables with the ones in COMBAT-BASELINE.md.
#
#   bash tools/dev/combat_baseline.sh              the whole baseline (3 heroes x by hand + AUTO, 17 stages, 12 fights
#                                                  each = about 1,200 fights; about 20 minutes on 6 cores), then the tables
#   bash tools/dev/combat_baseline.sh kits         make tools/kits_today.json again (after ANY change to prices,
#                                                  rewards, income or Fuel), then print the kit of every stage
#   bash tools/dev/combat_baseline.sh table [dir]  only build the tables again from the logs already in [dir]
#   bash tools/dev/combat_baseline.sh quick        Rook only, 2 fights a stage (a five-minute sanity check)
#
# Settings (environment): BL_OUT = where the logs and tables go (default captures_review/c0base/baseline, not in git),
# BL_RUNS (12; 6 is too few: a coin-flip stage swings by 3 fights in 6), BL_STAGES ("1-12,20,30,40,50,60"), BL_HEROES ("rook sparks gizmo" = sidearm, twin pistols, heavy
# cannon), BL_PILOTS ("human auto"), BL_JOBS (6 = Godot runs side by side, each in its OWN save folder),
# GODOT (the console exe), BL_TAG (save-folder tag, default c0base).
# Any SIM_* setting of tools/balance_sim.gd passes straight through (e.g. SIM_PLAYER=light bash ... ).
#
# It never touches the real save: every Godot run gets an override.cfg with its own save folder
# (skybound_sim_<tag>_<n>), removed at the end. It refuses to start while an override.cfg is already there.
set -u
cd "$(dirname "$0")/../.." || exit 1
ROOT="$(pwd)"
GODOT="${GODOT:-$HOME/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="${BL_OUT:-captures_review/c0base/baseline}"
RUNS="${BL_RUNS:-12}"
STAGES="${BL_STAGES:-1-12,20,30,40,50,60}"
HEROES="${BL_HEROES:-rook sparks gizmo}"
PILOTS="${BL_PILOTS:-human auto}"
JOBS="${BL_JOBS:-6}"
TAG="${BL_TAG:-c0base}"
MODE="${1:-all}"

godot_run() {   # godot_run <save folder tag> <log> <script> [ENV=val ...]: one headless run in its own save folder
	local tag="$1" log="$2" scr="$3"; shift 3
	# override.cfg is read once, when Godot starts: write it, start, give Godot a moment to read it, then the next
	# run may write its own. (mkdir is the lock: two starts never share one override.cfg.)
	while ! mkdir "$ROOT/.bl_lock" 2>/dev/null; do sleep 1; done
	sed "s/skybound_sim/skybound_sim_${TAG}_${tag}/" tools/sim_override.cfg > override.cfg
	env "$@" "$GODOT" --headless --path . --script "$scr" > "$log" 2>&1 &
	local pid=$!
	# (review, 9 Dec) not a blind 6 seconds: on a busy PC a start can take longer. Godot prints its first line only
	# after it has read override.cfg, so wait for the log to hold something (90 s at most), then a little more.
	# (A run that still missed its override.cfg stops itself: both tools refuse a save folder that is not a test one.)
	local w=0
	while [ ! -s "$log" ] && kill -0 $pid 2>/dev/null && [ $w -lt 90 ]; do sleep 1; w=$((w + 1)); done
	sleep 4
	rm -f override.cfg
	rmdir "$ROOT/.bl_lock"
	wait $pid
}

if [ -e override.cfg ]; then
	echo "override.cfg is already there (another Godot test is running, or one was left behind): not starting"; exit 1
fi
rmdir "$ROOT/.bl_lock" 2>/dev/null
mkdir -p "$OUT"

if [ "$MODE" = "kits" ]; then
	# the economy model plays its test players with the game's own rules and notes what they own at every stage
	godot_run kits "$OUT/kits_paced.log" res://tools/dev/economy_check.gd ECON_ONLY=light,regular ECON_KITLOG=1 ECON_KITS=0 ECON_DAYS=1 ECON_KITFILE=res://tools/kits_today.json
	godot_run kits "$OUT/kits_rush.log" res://tools/dev/economy_check.gd ECON_ONLY=light,regular ECON_KITLOG=1 ECON_RUSH=1 ECON_KITS=0 ECON_DAYS=1 ECON_KITFILE=res://tools/kits_today.json
	grep -h "^KITFILE" "$OUT/kits_paced.log" "$OUT/kits_rush.log"
	godot_run kits "$OUT/kits_now.txt" res://tools/balance_sim.gd SIM_KITS=1 SIM_KIT=auto SIM_STAGES=1-60
	grep "^KIT " "$OUT/kits_now.txt"
	exit 0
fi

if [ "$MODE" = "quick" ]; then
	HEROES="rook"; RUNS=2
fi

if [ "$MODE" != "table" ]; then
	n=0
	for hero in $HEROES; do
		for pilot in $PILOTS; do
			n=$((n + 1))
			log="$OUT/${hero}_${pilot}.log"
			echo "start: $hero, $pilot, stages $STAGES, $RUNS fights each -> $log"
			godot_run "$n" "$log" res://tools/balance_sim.gd SIM_KIT=auto SIM_HERO="$hero" SIM_PILOT="$pilot" SIM_STAGES="$STAGES" SIM_RUNS="$RUNS" &
			while [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; do sleep 2; done
		done
	done
	wait
else
	OUT="${2:-$OUT}"
fi

# ---- the tables: one row a stage from the BL lines (tools/balance_sim.gd _finish)
TABLES="$OUT/tables.md"
: > "$TABLES"
for hero in $HEROES; do
	for pilot in $PILOTS; do
		log="$OUT/${hero}_${pilot}.log"
		[ -f "$log" ] || continue
		if grep -q "SCRIPT ERROR\|Parse Error\|user data dir is\|has no '.*' row for stage" "$log"; then echo "!! errors in $log (first: $(grep -m1 "SCRIPT ERROR\|Parse Error\|user data dir is\|has no '.*' row for stage" "$log"))"; fi
		if ! grep -q "^BL " "$log"; then echo "!! no fights in $log: do not trust this table"; fi
		{
			echo ""
			echo "### $hero, $( [ "$pilot" = human ] && echo "by hand" || echo "$pilot" )"
			echo ""
			echo "| Stage | Kit (hero / weapon / buildings) | Won | Fight length, won (s) | Fight length, lost (s) | Ended by | Wave reached when lost | Card stops | First stop (s) | Stops in first 30 s | Shortest / longest gap (s) | Seconds a stop | First evolution (s) | Most bugs on screen | Lowest hull %, average of won fights | Cards offered | Earned, not offered | Most picks in one stop |"
			echo "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"
			awk -v pilot="$pilot" '
				# (AUTO opens after stage 3 in the game: before that the sim hero just stands there, so no AUTO rows for 1-2)
				/^BL / && pilot == "auto" && $2 + 0 < 3 { next }
				/^\[hero Lv\./ {
					# the kit of this fight: "[hero Lv.10 2-star DEF 1, weapon Lv.4, base a 2 + b 2, pilot ..."
					k = $0; sub(/^\[hero Lv\./, "", k); hl = k; sub(/ .*/, "", hl)
					st = k; sub(/-star.*/, "", st); sub(/.* /, "", st)
					wl = k; sub(/.*weapon Lv\./, "", wl); sub(/,.*/, "", wl)
					bs = k; sub(/.*, base /, "", bs); sub(/, pilot.*/, "", bs)
					gsub(/[a-z_]+ /, "", bs); gsub(/ \+ /, "-", bs)
					s = $0; sub(/.*\] stage +/, "", s); sub(/ .*/, "", s)
					kit[s + 0] = hl " (" st "*) / " wl " / " bs
				}
				/^BL / {
					s = $2 + 0; n[s]++
					if (!(s in seen)) { seen[s] = 1; order[++ns] = s }
					if ($4 == "WIN") { w[s]++; tw[s] += $5; hull[s] += $15 } else { tl[s] += $5; wv[s] += $6; why[s, $4]++ }
					waves[s] = $7
					pk[s] += $8; if ($9 >= 0) { f[s] += $9; fn[s]++ }
					if ($10 >= 0 && (!(s in gmin) || $10 < gmin[s])) gmin[s] = $10
					if ($11 > gmax[s]) gmax[s] = $11
					e30[s] += $12; tt[s] += $5
					if ($13 >= 0) { ev[s] += $13; evn[s]++ }
					if ($14 > peak[s]) peak[s] = $14
					# (c2a: since the pick bank a stop may hold several picks; a log from before it has no such columns: one card a stop)
					if (NF >= 19) { cards[s] += $17; left[s] += $18; if ($19 > most[s]) most[s] = $19 } else { cards[s] += $8; if ($8 > 0 && most[s] < 1) most[s] = 1 }
				}
				END {
					for (i = 1; i <= ns; i++) {
						s = order[i]; l = n[s] - w[s]
						by = ""
						if (why[s, "hull"] > 0) by = by "base " why[s, "hull"]
						if (why[s, "hp"] > 0) by = by (by == "" ? "" : ", ") "hero " why[s, "hp"]
						if (why[s, "timeout"] > 0) by = by (by == "" ? "" : ", ") "sim time limit " why[s, "timeout"]
						printf "| %d | %s | %d of %d | %s | %s | %s | %s | %.1f | %s | %.1f | %s | %s | %s | %d | %s | %.1f | %.1f | %d |\n", s, kit[s], w[s], n[s],
							(w[s] > 0 ? sprintf("%.0f", tw[s] / w[s]) : "-"), (l > 0 ? sprintf("%.0f", tl[s] / l) : "-"), (by == "" ? "-" : by),
							(l > 0 ? sprintf("%.1f of %d", wv[s] / l, waves[s]) : "-"), pk[s] / n[s], (fn[s] > 0 ? sprintf("%.0f", f[s] / fn[s]) : "-"), e30[s] / n[s],
							((s in gmin) ? sprintf("%.0f / %.0f", gmin[s], gmax[s]) : "-"), (pk[s] > 0 ? sprintf("%.0f", tt[s] / pk[s]) : "-"),
							(evn[s] > 0 ? sprintf("%.0f (%d of %d fights)", ev[s] / evn[s], evn[s], n[s]) : "none"), peak[s], (w[s] > 0 ? sprintf("%.0f", hull[s] / w[s]) : "-"),
							cards[s] / n[s], left[s] / n[s], most[s]
					}
				}' "$log"
		} >> "$TABLES"
	done
done
echo "tables: $TABLES"
cat "$TABLES"
