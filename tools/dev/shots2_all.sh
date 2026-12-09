#!/bin/sh
# The whole picture set of REVIEW-shots2.md into captures_review/shots2/<name>/ :  sh tools/dev/shots2_all.sh before|after [shots|wall]
N="$1"
R="sh tools/dev/shots2_run.sh"
if [ "$2" != "wall" ]; then
for W in 480 864; do
	O="captures_review/shots2/$N/w$W"
	$R $O $W S2_MODE=row S2_STAGE=26 S2_TAG=row_dark
	$R $O $W S2_MODE=row S2_STAGE=35 S2_TAG=row_ice
	$R $O $W S2_MODE=fight S2_STAGE=8 S2_TAG=s08 S2_MIN=4 S2_N=3
	$R $O $W S2_MODE=fight S2_STAGE=10 S2_TAG=s10_mother S2_KIND=bossgoo S2_MIN=2 S2_N=2 S2_MAX=14000
	$R $O $W S2_MODE=fight S2_STAGE=10 S2_TAG=s10_poison S2_KIND=poison S2_MIN=1 S2_N=2 S2_MAX=14000
	$R $O $W S2_MODE=fight S2_STAGE=16 S2_TAG=s16 S2_MIN=4 S2_N=3
	$R $O $W S2_MODE=fight S2_STAGE=27 S2_TAG=s27 S2_MIN=6 S2_N=3
	$R $O $W S2_MODE=fight S2_STAGE=35 S2_TAG=s35 S2_MIN=6 S2_N=4
	$R $O $W S2_MODE=fight S2_STAGE=47 S2_TAG=s47 S2_MIN=8 S2_N=3
	$R $O $W S2_MODE=fight S2_STAGE=58 S2_TAG=s58 S2_MIN=12 S2_N=3
	$R $O $W S2_MODE=fight S2_STAGE=5 S2_TAG=s05_spines S2_KIND=spine S2_MIN=3 S2_N=2 S2_MAX=14000
done
fi
if [ "$2" != "shots" ]; then
for W in 480 864; do
	O="captures_review/shots2/$N/wall$W"
	$R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive
	$R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_reduced S2_REDUCED=1
	$R $O $W S2_MODE=thorn S2_STAGE=5 S2_TAG=hive_saver S2_PERF=saver
	$R $O $W S2_MODE=thorn S2_STAGE=35 S2_TAG=ice
done
fi
