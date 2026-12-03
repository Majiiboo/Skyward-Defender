#!/bin/bash
# Building / toys sweep (REVIEW-buildings-2.md): the same coins spent four ways (balance_sim SIM_BUILD),
# stages 20, 35, 50, 8 fights each, human pilot. Needs an override.cfg with a "sim" save folder.
#   bash tools/dev/bld_sweep.sh OUTDIR TAG build...      (STG= and RUNS= override the stages and fights)
cd "$(dirname "$0")/../.."
OUT=$1; shift
TAG=$1; shift
GODOT=${GODOT:-/c/Users/rudyd/Desktop/Godot_v4.7.2-stable_win64_console.exe}
for B in "$@"; do
  SIM_KIT=expect SIM_BUILD=$B SIM_PILOT=human SIM_STAGES=${STG:-20,35,50} SIM_RUNS=${RUNS:-8} "$GODOT" --headless --path . --script res://tools/balance_sim.gd > "$OUT/${TAG}_$B.log" 2>&1
done
echo done
