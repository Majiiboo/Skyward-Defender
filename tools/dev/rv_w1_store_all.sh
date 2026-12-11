#!/usr/bin/env bash
# Every picture of REVIEW-rv_w1_store.md:  bash tools/dev/rv_w1_store_all.sh <b_|a_> ["480 864"]
P="${1:-a_}"; WS="${2:-480 864}"
S=tools/dev/rv_w1_store_shot.sh
H=res://hub.tscn
for W in $WS; do
for sv in early rich; do
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=0" bash $S ${P}pods_$sv $sv $W
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1" bash $S ${P}supplies_$sv $sv $W
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=3" bash $S ${P}looks_$sv $sv $W
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=4" bash $S ${P}crystals_$sv $sv $W
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" bash $S ${P}miles_$sv $sv $W
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=4" bash $S ${P}coll_$sv $sv $W
	CAP_SCENE=res://patrol_page.tscn bash $S ${P}patrol_$sv $sv $W 90
	CAP_SCENE=$H CAP_CALL="_dbg_fuel" CAP_AT=40 bash $S ${P}fuel_$sv $sv $W
	CAP_SCENE=$H CAP_CALL="_dbg_field_guide|1" CAP_AT=40 bash $S ${P}guide_$sv $sv $W
	CAP_SCENE=$H CAP_CALL="_dbg_whats_new" CAP_AT=40 bash $S ${P}news_$sv $sv $W
done
CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" bash $S ${P}miles_trophy tools/dev/save_trophy.json $W
CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=4,book_cat=1" bash $S ${P}coll_bosses_early early $W
CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=0" bash $S ${P}pods_slim tools/dev/save_w1_pods.json $W
CAP_SCENE=res://patrol_page.tscn bash $S ${P}patrol_loot tools/dev/save_w1_patrol.json $W 90
if [ "$P" != "b_" ]; then
	for sv in early rich; do
		CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1,supply_kind=Coins" bash $S ${P}supplies_coins_$sv $sv $W
		CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1,supply_kind=Special" bash $S ${P}supplies_parts_$sv $sv $W
	done
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" CAP_ON=quests.gd CAP_CALL="_dbg_trophy|6" CAP_AT=60 bash $S ${P}miles_sheet_rich rich $W 130
else
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1" CAP_SCROLL=560 bash $S ${P}supplies_scroll_rich rich $W
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1" CAP_SCROLL=1200 bash $S ${P}supplies_scroll2_rich rich $W
fi
done
