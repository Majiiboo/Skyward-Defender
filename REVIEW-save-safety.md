# Save safety review (2026-11-30, branch worktree-agent-ade5bb4d8175f266a)

The whole game lives in one file on the phone: `skybound_save.json`. This review looked at every place
that reads or writes it, built one shared, safe way to do both (`save_io.gd`), moved every page onto it,
and tested it by breaking the file on purpose.

## In one paragraph

Before: every page opened the save file and wrote straight into it. Opening a file for writing empties it
first, so a phone that died, or an app that Android closed, in that instant left an empty or half file. The
next start then read "nothing", quietly began a new game, and the first tap wrote that new game over the
old one. AppGuard (2026-11-25) already softened this with a spare copy made at start-up and when the app
goes to the background. Now: a write goes to a separate temp file, is checked, and only then swaps places
with the real file, so the real file is always whole. A second copy of the previous good save is kept. A
file that does not read is never overwritten: it is moved aside and kept. Nothing is thrown away quietly.

## What was built

`save_io.gd` (class `SaveIO`, static, no node, works in the tools too):

| Call | What it does |
|---|---|
| `SaveIO.exists()` | Is there a save. It first checks the file reads; if not, it puts a spare back **before** any page opens it. |
| `SaveIO.read()` | The save. Main file, else the finished temp file, else the `.bak`. `{}` only for a real new player (or when everything is unreadable, see below). |
| `SaveIO.write(d)` | Temp file, flush, size check, rename over the real file. Returns true when it is on disk. |
| `SaveIO.wipe()` | A new player on purpose (the developer reset): removes the save and its spares. |

Files in the save folder:

- `skybound_save.json`: the save.
- `skybound_save.bak`: the previous good save. Replaced at most once a minute (and on the first write
  after the game starts), and only by a file that is known to read. AppGuard also refreshes it at start-up
  and when the app goes to the background, as before.
- `skybound_save.tmp`: only exists for the instant of a write. One left behind means a write was killed;
  it is ignored if the real file is fine, and used if it is complete and the real file is gone.
- `skybound_save.broken-<time>`: a save that could not be read, kept byte for byte. The newest three are
  kept, older ones are removed so they cannot pile up.

Three small stamps are now written into the save:

- `"version": 1` and one function, `SaveIO._migrate`, which is the single place a future change of the
  save's shape will be handled. Version 1 is "the save exactly as it was", so nothing is converted today.
  A save from a newer build keeps its own, higher number.
- `"rev"`: goes up by one with every real write. It lets the helper notice a page writing an **old** copy
  of the save over a newer one (see "stale copies" below).
- `"saved_at"`: the time of the write. `cloud.gd` was written to read this key and nothing was setting it.

Also: a write that would change nothing is skipped (less wear on the phone's storage), and an empty save
is refused (an empty dictionary is what a failed read looks like, never a real save).

## Every read and write site

All of these now go through SaveIO. The edit at each was one to three lines; nothing else in those files moved.

| File | Site | Reads | Writes | How often |
|---|---|---|---|---|
| `progress.gd` | `Progress.read` / `Progress.write` | yes | yes | The shared pair: about 220 calls from hub, store, quests, modes, forge, star chart, run map, season, research, settings, energy, hints, tips, spin sheet, stage map, dev tools. Each is a tap or a page opening. |
| `battle.gd` | `_read_save` / `_write_save(patch)` | yes | yes | 58 calls. `_write_save` reads the file again, changes its keys, writes: about 8 small writes at the start of a fight (they clear the "which mode" ask), one per new enemy met or new card seen, one per switch (AUTO, speed), and a burst of 8 to 12 at the end of a fight. **Nothing writes every frame or every second.** |
| `gear.gd` | `_read`, `_save`, `_write_data`, `_save_drone`, `_toggle_suit`, `_merge`, `_merge_gear`, `_quick_merge`, `_pay_upgrade` | yes | 8 sites | One per tap (upgrade, equip, merge). |
| `hub.gd` | `_load_save`, `_write_selection` | yes | yes | **Home reads the save twice every 2 seconds** (the power counter's timer calls `Progress.read` and `_load_save`). It only reads. `_write_selection` writes when the stage arrows are tapped. |
| `modes.gd` | `_load`, `_save_patch` | yes | yes | Page open; a tap. |
| `afk_wallpaper.gd` | `_load_pilot` | yes | no | When Home shows. |
| `pilot_sprite.gd` | `load_style` | yes | no | Once. |
| `dev_tools.gd` | `fresh` | no | deletes | Developer reset: now also removes the spares (otherwise the `.bak` would bring the old save straight back). |
| `app_guard.gd` | `_ready` | check | `.bak` copy | One line added: SaveIO checks the save first, so a broken file is kept aside before AppGuard would have overwritten it with the backup. |
| `fight_preview.gd` | the Try window | no | no | Uses a copy in memory; `battle.gd` refuses to write while it is open. Safe. |

Left as they are, on purpose (they are test tools with their own save folders and they stay compatible):
`tools/balance_sim.gd`, `tools/dev/capture.gd`, `modes_check.gd`, `expedition_sim.gd`, `tap_test.gd`,
`scroll_test.gd`, `boss_shot.gd`, `store_shots.gd`. They drop a made-up save file in place and the game
then reads it through SaveIO. Checked after the change: balance_sim (stages 3 and 6 played and won),
modes_check (23 of 23 cases: normal, horde, event, bounty, daily, lost fights), capture (hub, gear, store, quests,
modes opened with `save_rich.json`; the Heroes page looked at). One thing to know: those folders now also
hold a `.bak`, so a tool run with **no** save file in a folder that has an old `.bak` gets that old save
back, not a new player. Delete the folder for a true fresh start.

## What the audit found

1. **Writes were not safe against a crash (fixed).** 12 write sites opened the real file for writing, which
   empties it, then wrote. Six of them (two in `gear.gd`, and `battle.gd`, `hub.gd`, `modes.gd`, `progress.gd`) did not close
   the file themselves.

2. **A failed read quietly became a new game (fixed).** Every reader fell through to `{}` when the file was
   empty or cut short, and the next write (on Home: tapping a stage arrow; in a fight: the first line of
   set-up) wrote that near-empty save over the file. With AppGuard this needed the damage to happen
   while the app was running, which is exactly when a write is killed. Now a reader can only get `{}` when
   there truly is no save anywhere, or when the main file, the temp file and the backup are **all**
   unreadable, and in that case the broken file is kept aside first.

3. **Stale copies: one page writing an old save over another's newer one (not fixed, now visible).**
   Two shapes of this exist:
   - *A page keeps the whole save and writes it back later.* Mostly the code is careful: nearly every
     button reads the save fresh, changes it, writes it at once. `SaveIO` now counts and names any write
     of an older copy over a newer one (`SaveIO.stale_writes`, and in a debug build a printed line saying
     which keys were put back). In the runs made for this review (23 cases of modes_check: normal, horde, event,
     bounty, daily, lost fights; three simulator stages; five menu pages opened) it never fired. That is not proof for
     every button: it has not been watched while a person taps through the menus.
   - *A page keeps a few numbers and lays them over a fresh read.* `gear.gd` keeps `coins`, `gear`, `hero`
     and `drone` from when the page opened, and `_save()` / `_save_drone()` write its own `coins` back.
     If something else changed the coins while the Heroes page stayed open (a reward paid through
     `Progress`), the page would write the older number. The page does refresh `coins` after its own
     purchases, and I found no case that goes wrong today, but this is the pattern to watch. The helper
     cannot see this kind, because the dictionary itself is fresh.
   A real fix is one in-memory save shared by everyone. That is the restructuring you said not to do now.

4. **Numbers.** The file format has no whole numbers: `1234` comes back as `1234.0` (confirmed on Godot
   4.7.2 by the test). The code already wraps what it reads in `int()` almost everywhere; a pattern search
   over every root script for a save value used in a sum, a comparison or as a list index without `int()`
   found none. Dictionary keys are always text in the file, and the code already uses text keys for
   stage numbers (`stars`). A search is not a proof; nothing was found, nothing was changed.

5. **Keys that grow without limit: none found.** Every list in the save is a list of things the game has a
   fixed number of (enemies seen, cards seen, notes read, offers bought, hints seen), or is trimmed
   (`gear.recent`). Rudy's test save on the PC is 136 bytes; the richest made-up test saves are 1 to 3 KB;
   a long-played phone save should stay in the tens of KB.

6. **Write frequency.** No timer and no per-frame code writes the save. The busiest moment is the end of a
   fight: 8 to 12 writes in one frame, each one reading the file again first. Measured on this PC: a write
   3 to 5 ms, a read 1 to 2 ms for a 1 KB save (so about 50 ms once, on the end screen, where nothing is
   moving). I did **not** add delayed or batched writing: a write that waits can be lost if the app is
   killed in the wait, and nothing writes often enough to need it. Identical writes are skipped instead.

7. **Home reads the file about once a second, for ever** (two reads per 2-second tick). Harmless but
   wasteful on a phone that is supposed to rest at 30 fps; a one-line change in `hub.gd` (read once per
   tick) would halve it. Left alone because another builder may be in `hub.gd`.

## Tests (`tools/dev/save_check.gd`)

It works in its own sub-folder (`save_check/`) and never touches a real save, so it is safe to run anywhere.
The smoke check runs a quick version of it on every run (all smoke checks still pass: `SMOKE OK`).

| Case | Result |
|---|---|
| Normal round trip (numbers, text, nested lists) | Comes back the same; the stamps are in; no temp file left |
| The same save written again | Skipped, nothing written |
| An empty save written | Refused; the real save untouched |
| The `.bak` | Holds the save from before; not replaced twice in a minute; replaced again after the wait |
| A page writes an old copy over a newer save | Counted, and the lost key named |
| File cut in half | The `.bak` comes back; the cut file is kept aside; play goes on |
| Empty file (0 bytes) | The `.bak` comes back |
| Garbage, and files that are valid but not a save (`[1,2,3]`, `"hello"`, `12`, `{}`, `null`) | The `.bak` comes back |
| Main file missing, good `.bak` | The `.bak` comes back |
| Both broken | A fresh start, **and** the broken save is kept byte for byte; the new game saves beside it |
| Killed mid-write (a half temp file left behind) | The real save is read; the next write goes through |
| Killed after the temp file was finished, real file gone | The temp file is taken as the save |
| A save from a newer build | Keeps its version number |
| Six broken files in a row | Only the newest three are kept |
| Reset on purpose | A new player; the `.bak` does not come back |
| A 2.3 MB save | Written in about 75 to 95 ms, read in about 90 to 100 ms, whole; a cut copy of it never becomes the `.bak` |

## What was NOT checked

- **A real phone.** Everything ran on Windows. On Android the swap of temp file and real file is a single
  step of the system; on Windows Godot may remove the old file an instant before the rename, which is why
  the reader also knows how to pick up a finished temp file. The Android path is the simpler one, but it
  has not been run.
- **A real power cut.** "Killed mid-write" was simulated by leaving files in the state a kill would leave.
  The engine gives a script no way to force the data all the way onto the storage chip (it can flush to
  the system, not through it), so in a true battery-pull the newest write can still be lost. The save from
  before it is what you get back, not an empty game.
- **A full disk.** The code path is there (the temp file is checked for size and the real save is left
  alone if it is short), but I did not fill a disk to see it.
- **Tapping through the menus by hand** with the stale-write counter on. Worth doing once in a debug build:
  any line starting `SaveIO: an older copy` names the keys a page just put back.
- **The player is not told** when a save was restored. `SaveIO.recovered` says what happened ("bak", "tmp",
  "lost"); showing a line on Home is a small job for whoever owns `hub.gd`.

## For Rudy to decide

1. When both copies are unreadable the game starts fresh and keeps the broken file. Do you want a line on
   Home for that ("Your save could not be read. A copy was kept.") and for the milder case ("Your save was
   restored from the backup")? Both are one sentence of text and no art.
2. The `.bak` waits a minute between refreshes. A shorter wait keeps it fresher; a longer one keeps it
   further from a save that is "valid but wrong". A minute is my pick.

## Cloud save: what it would need (not built)

1. A Google Play Console app with **Play Games Services** switched on and "Saved Games" enabled, and the
   Play Games plugin added to the Android build (the code in `cloud.gd` already expects it and does nothing
   without it). The iPhone equivalent is iCloud key-value storage.
2. The player signs in with his Play Games account (Android does this without a form on most phones);
   with no sign-in the game plays exactly as now.
3. Upload: after a fight ends and when the app goes to the background, send the same JSON text as one
   "snapshot" with its `saved_at` time and a progress number. The save is tens of KB; the limit is 3 MB.
4. Download: at start-up, compare the phone's save with the cloud's. `Cloud.choose` already holds the rule
   (new phone takes the cloud; further **and** newer wins; otherwise ask the player), and the phone's
   save is copied aside before a cloud copy ever replaces it. With SaveIO the replace itself is now safe.
5. It needs testing on two real phones with one account (the conflict screen cannot be tested on a PC),
   a line in the privacy policy and the store's data form ("game progress, linked to your Play Games
   account, for backup"), and a way to switch it off.

## Is anything personal in the save?

No. It holds game state only: coins, crystals, levels, what is owned, which stages are cleared, settings
switches, timers and dates of daily things. No name, e-mail, account, device id, location or advertising
id is read or stored, and the game makes no network calls. The only text a player can type that is stored
is the name of a loadout (14 letters at most, on the old gear page) and the list of gift codes already redeemed (the codes are
ours, the same for everyone, kept so one cannot be used twice). The new `saved_at` stamp is a time, not an identity.
