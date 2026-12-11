#!/bin/bash
# Review 2 of the first minutes: the numbers, measured again and with a WEAK pilot added (tools/balance_sim.gd).
#   bash tools/dev/rv_fm2_measure.sh [out file]      (from the repo root; about half an hour; nothing else may use override.cfg)
#   N1 / N2 = fights a row on stage 1 / on stages 2-5 (30 / 15); PILOTS="weak" STAGES2="3,4" SKIP1=1 = only those rows
# Pilots: human (the tool's test player), auto (the game's autopilot), weak (the test player with SIM_WEAK=12: a thumb twelve
# times slower, deciding twelve times less often; the nearest the tool has to a first-timer who lets bugs through).
# Rows: stage 1 BEFORE (older save: Shield Generator, old lesson) and AFTER (new save, no building);
#       stages 2-5 BEFORE and with each of the three buildings ALONE.
# Each row prints: wins, and the averages over its fights of time, shield left and hull left at the end, lowest shield.
# (The tool's first AUTO fight of a batch is a dud, 0 kills: rows of the autopilot leave out a fight with 0 kills.)
G="/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe"
OUT="${1:-captures_review/rv_fm2/measure.txt}"
mkdir -p "$(dirname "$OUT")"
: > "$OUT"
sed 's/skybound_sim/skybound_sim_rv_fm2/' tools/sim_override.cfg > override.cfg
N1=${N1:-30}
N2=${N2:-15}
row() {   # label ; the SIM_* come from the environment
	"$G" --headless --path . --script res://tools/balance_sim.gd 2>&1 | awk -v lab="$1" '
		/ stage +[0-9]+ run +[0-9]+ / { st=$0; sub(/.* stage +/, "", st); sub(/ .*/, "", st); st+=0
			k=$0; sub(/.* kills +/, "", k); sub(/ .*/, "", k); kills=k+0
			t=$0; sub(/.* wave +[0-9]+\/ *[0-9]+ +/, "", t); sub(/s .*/, "", t); tm=t+0
			win = ($0 ~ / WIN /) ? 1 : 0 }
		/shield min +[0-9]+%/ { m=$0; sub(/.*shield min +/, "", m); sub(/%.*/, "", m); smin=m+0
			h=$0; sub(/.*hero health min +/, "", h); sub(/%.*/, "", h); hmin=h+0 }
		/hull left +[0-9]+%/ { a=$0; sub(/.*hull left +/, "", a); sub(/%.*/, "", a); b=$0; sub(/.*shield left +/, "", b); sub(/%.*/, "", b)
			if (kills > 0) { n[st]++; w[st]+=win; T[st]+=tm; HL[st]+=a; SL[st]+=b; SM[st]+=smin; HM[st]+=hmin
				if (!(st in lo) || smin < lo[st]) lo[st]=smin; if (!(st in hl) || a+0 < hl[st]) hl[st]=a+0 } else dud[st]++ }
		END { for (s=1; s<=60; s++) if (s in n) printf "%-34s stage %d  won %2d/%2d  time %3.0fs  shield left %3.0f%%  hull left %3.0f%% (worst %3.0f%%)  lowest shield avg %3.0f%% (worst %3.0f%%)  hero health low avg %3.0f%%%s\n", lab, s, w[s], n[s], T[s]/n[s], SL[s]/n[s], HL[s]/n[s], hl[s], SM[s]/n[s], lo[s], HM[s]/n[s], (dud[s] > 0 ? "  (duds left out: " dud[s] ")" : "") }' | tee -a "$OUT"
}
for P in ${PILOTS:-human auto weak}; do
	export SIM_PILOT=$P SIM_KIT=auto SIM_WEAK=1
	if [ $P = weak ]; then export SIM_PILOT=human SIM_WEAK=${WEAK:-12}; fi
	[ "$SKIP1" = 1 ] || SIM_FM=old SIM_STAGES=1 SIM_RUNS=$N1 row "$P BEFORE (Shield Gen default)"
	[ "$SKIP1" = 1 ] || SIM_FM=new SIM_STAGES=1 SIM_RUNS=$N1 row "$P AFTER (no building)"
	SIM_FM=old SIM_STAGES=${STAGES2:-2-5} SIM_RUNS=$N2 row "$P BEFORE (Shield Gen default)"
	for B in shield_gen armory repair_bay; do
		SIM_FM=new SIM_FIRST=$B SIM_STAGES=${STAGES2:-2-5} SIM_RUNS=$N2 row "$P only $B"
	done
done
rm -f override.cfg
echo DONE | tee -a "$OUT"
