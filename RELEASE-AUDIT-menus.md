# Release audit: menu pages (dev369)

Every page was opened with three test saves (brand new, stage 13, stage 61 with everything)
at 480 x 960, and Home / Heroes / Base / Modes / the Level Up sheet also at 480 x 800 and
480 x 1040. Not opened: Store and Settings (the lead is working in them; only their code was
read), the Welcome back and What is new sheets, the Wingmate and Loadout rename pop-ups, the
Daily Spin, and the first-time hint cards beyond the one on Quests.

## What is wrong, page by page

| Page | What is wrong | Fixed or proposed |
|---|---|---|
| Home > menu (top right) | Said "Mail, log-in rewards and community come with the online update (2.0)": a promise of things that do not exist | FIXED: the pop-up shows the build number and Settings only (hub.gd) |
| Heroes > Hero | The Loadout square showed a big "0" when no kit is in use | FIXED: shows a dash (gear.gd) |
| Heroes > Workshop | A hidden line "turret modules: coming soon" was still in the code (old look only, not on screen) | FIXED: removed (gear.gd) |
| Modes | A "Boss Rush / COMING SOON" entry was still in the old table (old look only, not on screen; the real Boss Rush card works) | FIXED: entry removed (modes.gd). The words "Coming soon" remain in the unused old card code |
| Expedition (a run) | The three choices at your stop sat side by side and their words were cut: "Build an upgra", "Tougher bugs" | FIXED: the choices at your stop are stacked full width, every line reads in full (run_map.gd) |
| Fight: pause, win, lose | The button says "Back to Hub"; every other page calls it Home | PROPOSED (battle.gd, `_toggle_pause` pause panel and `_show_end`): "Back to Home" |
| Heroes > Talents star map | Every tenth-cycle star "TUR  Turret damage +2%" does nothing: turrets are gone and nothing reads the number. Four of the forty stars (2, 12, 22, 32) are paid for and give nothing | PROPOSED (talents.gd `CYCLE`): change that star to something that exists, for example drone damage |
| Quests > Daily | "Upgrade gear 2 times" (`d_upgrade2`): there is no gear any more. It still counts (hero levels, weapon, drone, talents), so it can be finished, but the words are stale | PROPOSED (progress.gd `DAILY_POOL`): "Upgrade 2 times" or "Level up 2 times" |
| Quests > Daily | "Merge in the Workshop" (`d_merge1`) is in the pool for everyone, but the Workshop only opens after stage 8: a new player can be given a task he cannot do that day | PROPOSED (progress.gd): leave it out of the roll until the Workshop is open |
| Quests > Daily | "Build or level a base building" (`d_turret1`) can come up before the Base opens (after stage 5) | PROPOSED (progress.gd): same rule |
| Quests > Trophies | "Explorer: Reach planets 2 / 4 / 6" and the rest can all be finished. No dead trophies found | none |
| Quests > Trophies | The medals are thin code-drawn stars and each card has a long "Claim 95 crystals" button: the one tab that still looks older than the rest | PROPOSED: owner decides (art from Luna or leave) |
| Home pop-ups for new systems | Stale words in the unlock texts: Patrol "coins, parts, spare gear" (gear copies are gone), Drone "level it in Gear > Drone" (the tab is Heroes), Loadouts "kits of gear, turrets and drone", and a "Repeat quests" pop-up that points at a tab that no longer exists | PROPOSED (unlocks.gd `UNLOCKS`: patrol, drone, loadouts, repeat) |
| Home goal line | "Clear stage 5: Turrets" | PROPOSED (goals.gd line 51): "Clear stage 5: the Base" |
| Research | The price buttons read "500 · 30m" with no coin picture; every other price in the game shows the coin | PROPOSED (research_page.gd): small, cosmetic |
| Season | The page works; UNLOCK PREMIUM costs 800 crystals, which a free player earns slowly | owner decides (see below) |
| Store (code only) | Still has teaser tiles and "soon" words: `_teaser` ("COMING SOON" chip: Stage Pack, Season Pass "With events (2.0)", Event Tokens, Season Shop), `_fill_exchange` line "Events and seasons come with the online update (2.0)", pack lines "Paid: ... coming soon", buttons "<price>  soon", SOON pills in `_fill_crystals_clean` and `_fill_offers2` ("Weekly bundle"), toasts "Opens with the Google Play release" and "Comes with the online update" | PROPOSED: hide every real-money tile until billing works |
| Settings (code only) | `_switch(..., soon)` can draw a greyed "not built" switch; the reset text says "Commander suit ... every turret and trial" (line 203) | PROPOSED: check no row passes soon = true, reword line 203 |
| Element trials, Ranks, Event, Campaign map, stage sheet with bounty, story note, star chest, Collection, Base and its Details sheet, Drone, Weapon page, chips, mastery, Try window, Cards page, Level Up / Ascend, Ability, Stats | Looked right in all three saves; nothing unfinished found | none |

## Needs the owner's decision

1. Store: hide all the real-money tiles and "soon" pills for the first release, or wire billing first?
2. The "Turret damage" star on the talent map: what should it give instead?
3. Trophies tab look: leave as is for 1.0, or ask Luna for medal art?
4. The promise of an "online update (2.0)": it is gone from Home; it is still in the Store texts.
5. Internal words a reviewer could see: "Hub" on the fight screens.
