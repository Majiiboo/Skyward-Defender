#!/bin/sh
# The whole picture set of REVIEW-thorn3.md into captures_review/thorn3/<name>/ :  sh tools/dev/thorn3_all.sh before|after [trace]
# (the Thornwing's painted spine and its wall with the mist and the gap caps; the same seeded fights traced step by
# step, to show the fight itself did not move). Its own save folder: skybound_sim_thorn3.
N="$1"
export S2_KEY=thorn3
R="sh tools/dev/shots2_run.sh"
D="captures_review/thorn3/$N"
mkdir -p "$D"
if [ "$2" != "trace" ]; then
for W in 480 864; do
	O="$D/w$W"
	$R $O $W S2_MODE=row S2_STAGE=5 S2_TAG=row_hive
	$R $O $W S2_MODE=row S2_STAGE=35 S2_TAG=row_ice
	$R $O $W S2_MODE=fan S2_STAGE=5 S2_TAG=hive
	$R $O $W S2_MODE=fan S2_STAGE=35 S2_TAG=ice
	$R $O $W S2_MODE=fight S2_STAGE=5 S2_TAG=s05_spines S2_KIND=spine S2_MIN=3 S2_N=3 S2_MAX=14000
	$R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive
	$R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_reduced S2_REDUCED=1
	$R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_saver S2_PERF=saver
	$R $O $W S2_MODE=thorn S2_STAGE=35 S2_TAG=ice
	$R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_low S2_WALL_Y=90
	$R $O $W S2_MODE=wallcost S2_STAGE=5 S2_TAG=hive
	$R $O $W S2_MODE=wallcost S2_STAGE=5 S2_TAG=hive_saver S2_PERF=saver
done 2>&1 | tee "$D/log.txt"
fi
# the same seeded fights, traced every 250 steps (no pictures: S2_MIN=999)
for S in 1 2 3; do
	$R $D/trace 480 S2_MODE=fight S2_STAGE=5 S2_SEED=$S S2_TAG=s05_seed$S S2_MIN=999 S2_MAX=9000 S2_TRACE=250
done 2>&1 | tee "$D/trace.txt"
$R $D/trace 480 S2_MODE=fight S2_STAGE=8 S2_SEED=1 S2_TAG=s08_seed1 S2_MIN=999 S2_MAX=6000 S2_TRACE=250 2>&1 | tee -a "$D/trace.txt"
