#!/bin/bash
# Review 1 of the first minutes: the builder's numbers measured again (tools/balance_sim.gd, 30 fights a row on stage 1, 12 a row on stages 2 to 5).
#   bash tools/dev/rv_fm_measure.sh        (from the repo root; a few minutes)
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
sed 's/skybound_sim/skybound_sim_rv_fm1/' tools/sim_override.cfg > override.cfg
row() { "$G" --headless --path . --script res://tools/balance_sim.gd 2>&1 | grep -a -A8 "^stage  win" | grep -av "^stage  win" | cut -c1-200; }
lesson() { "$G" --headless --path . --script res://tools/balance_sim.gd 2>&1 | grep -a "FM lesson" | sed 's/;.*//' | sort | uniq -c | sort -rn | head -4; }
for P in human auto; do
	echo "== stage 1, $P, BEFORE (older save: Shield Generator, old lesson)"; SIM_FM=old SIM_STAGES=1 SIM_RUNS=30 SIM_PILOT=$P SIM_KIT=auto row
	echo "== stage 1, $P, AFTER (new save: no building, base asleep)"; SIM_FM=new SIM_STAGES=1 SIM_RUNS=30 SIM_PILOT=$P SIM_KIT=auto row
	echo "== stages 2-5, $P, BEFORE (older save)"; SIM_FM=old SIM_STAGES=2-5 SIM_RUNS=12 SIM_PILOT=$P SIM_KIT=auto row
	for B in shield_gen repair_bay armory; do
		echo "== stages 2-5, $P, AFTER, only $B"; SIM_FM=new SIM_FIRST=$B SIM_STAGES=2-5 SIM_RUNS=12 SIM_PILOT=$P SIM_KIT=auto row
	done
done
for B in shield_gen repair_bay armory; do
	echo "== stage 2 lesson, human, $B: when it came (30 fights)"; SIM_FM=new SIM_FIRST=$B SIM_STAGES=2 SIM_RUNS=30 SIM_PILOT=human SIM_KIT=auto lesson
done
echo "== stage 2 lesson, nobody steering (afk), armory"; SIM_FM=new SIM_FIRST=armory SIM_STAGES=2 SIM_RUNS=10 SIM_PILOT=afk SIM_KIT=auto lesson
rm -f override.cfg
