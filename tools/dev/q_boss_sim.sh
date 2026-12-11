#!/bin/sh
# q_boss (REVIEW-q_boss.md): the boss stages before and after the lower hover, by hand and on AUTO, four simulators
# side by side, each in its own save folder. From the project folder:
#   sh tools/dev/q_boss_sim.sh <out folder> [runs a stage, 20] [stages, "10,15,20,30,40,50,60"]
# before = SIM_BOSS_LOW=0 SIM_QUEEN_WARN=0.45 (every old height, the old warning). Same seeds on both sides.
G="${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}"
OUT="$1"; RUNS="${2:-20}"; ST="${3:-10,15,20,30,40,50,60}"
mkdir -p "$OUT"
for P in human auto; do
	for V in before after; do
		sed "s/skybound_sim/skybound_sim_q_boss_${P}_${V}/" tools/sim_override.cfg > override.cfg
		if [ "$V" = "before" ]; then
			SIM_BOSS_LOW=0 SIM_QUEEN_WARN=0.45 SIM_STAGES="$ST" SIM_RUNS="$RUNS" SIM_PILOT="$P" SIM_KIT=auto "$G" --headless --path . --script res://tools/balance_sim.gd > "$OUT/${P}_${V}.txt" 2>&1 &
		else
			SIM_STAGES="$ST" SIM_RUNS="$RUNS" SIM_PILOT="$P" SIM_KIT=auto "$G" --headless --path . --script res://tools/balance_sim.gd > "$OUT/${P}_${V}.txt" 2>&1 &
		fi
		sleep 12   # (the override is read as each one starts: the next may not rewrite it sooner)
	done
done
wait
rm -f override.cfg
echo "q_boss_sim: done"
