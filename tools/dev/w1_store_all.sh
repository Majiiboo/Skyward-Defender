#!/usr/bin/env bash
# Every review picture of REVIEW-w1_store.md:  bash tools/dev/w1_store_all.sh <prefix>   (prefix b_ = before, a_ = after)
# (store_tab takes the OLD tab numbers: 0 Pods, 1 Supplies, 3 Looks, 4 Crystals.)  About 25 minutes.
P="${1:-a_}"
S=tools/dev/w1_store_shot.sh
H=res://hub.tscn
for sv in early rich; do
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=0" bash $S ${P}pods_$sv $sv 120
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1" bash $S ${P}supplies_$sv $sv 120
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=3" bash $S ${P}looks_$sv $sv 120
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" bash $S ${P}quests2_$sv $sv 120
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=4" bash $S ${P}quests4_$sv $sv 120
	CAP_SCENE=res://patrol_page.tscn bash $S ${P}patrol_$sv $sv 90
	CAP_SCENE=$H CAP_CALL="_dbg_fuel" CAP_AT=40 bash $S ${P}pop_fuel_$sv $sv 110
	CAP_SCENE=$H CAP_CALL="_dbg_field_guide|1" CAP_AT=40 bash $S ${P}pop_guide1_$sv $sv 110
	CAP_SCENE=$H CAP_CALL="_dbg_whats_new" CAP_AT=40 bash $S ${P}pop_whatsnew_$sv $sv 110
	CAP_SCENE=res://trophy_wall.tscn bash $S ${P}trophy_$sv $sv 90
done
CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1" CAP_SCROLL=560 bash $S ${P}supplies_scroll_rich rich 120
CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1" CAP_SCROLL=1200 bash $S ${P}supplies_scroll2_rich rich 120
CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=4" bash $S ${P}crystals_rich rich 120
CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" bash $S ${P}quests2_trophy tools/dev/save_trophy.json 120
CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" CAP_SCROLL=500 bash $S ${P}quests2_scroll_rich rich 120
CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=4" CAP_SCROLL=500 bash $S ${P}quests4_scroll_rich rich 120
if [ "$P" != "b_" ]; then   # the new sub-tabs and sheets (nothing to compare them with before)
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1,supply_kind=Coins" bash $S ${P}supplies_coins_rich rich 120
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1,supply_kind=Special" bash $S ${P}supplies_parts_rich rich 120
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1,supply_kind=Coins" bash $S ${P}supplies_coins_early early 120
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=1,supply_kind=Special" bash $S ${P}supplies_parts_early early 120
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" CAP_ON=quests.gd CAP_CALL="_dbg_trophy|6" CAP_AT=60 bash $S ${P}quests2_sheet_rich rich 130
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=2" CAP_ON=quests.gd CAP_CALL="_dbg_trophy|3" CAP_AT=60 bash $S ${P}quests2_claimed_rich rich 130
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=4,book_cat=2" bash $S ${P}quests4_heroes_rich rich 120
	CAP_SCENE=$H CAP_META="hub_tab=NavQuests,quests_tab=4,book_cat=1" bash $S ${P}quests4_bosses_early early 120
fi
if [ "$P" != "b_" ]; then
	CAP_SCENE=$H CAP_META="hub_tab=NavStore,store_tab=0" bash $S ${P}pods_slim_rich tools/dev/save_w1_pods.json 120
	CAP_SCENE=res://patrol_page.tscn bash $S ${P}patrol_loot tools/dev/save_w1_patrol.json 90
fi
