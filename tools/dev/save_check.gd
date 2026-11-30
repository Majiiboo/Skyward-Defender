extends SceneTree
# SAVE SAFETY CHECK (save_io.gd). Breaks the save file in every way a phone can and looks at what comes back.
# It works in its OWN folder (user://save_check/), never on a real save, so it is safe to run anywhere:
#   godot --headless --path . --script res://tools/dev/save_check.gd
# The smoke check runs the quick version:  load("res://tools/dev/save_check.gd").run(true)
# run() returns the list of failures (empty = all good).

const DIR := "user://save_check/"

static var _fails: Array = []
static var _notes: Array = []

func _initialize() -> void:
	var fails := run(false)
	for n in _notes:
		print("  ", n)
	for f in fails:
		print("FAIL: ", f)
	print("SAVE CHECK OK" if fails.is_empty() else "SAVE CHECK FAILED (%d)" % fails.size())
	quit(0 if fails.is_empty() else 1)

static func _expect(ok: bool, what: String) -> void:
	if not ok:
		_fails.append(what)

static func _put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()

static func _cat(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""

static func _broken_files() -> Array:
	var out: Array = []
	var dir := DirAccess.open(DIR)
	if dir:
		for name in dir.get_files():
			if String(name).contains(".broken-"):
				out.append(String(name))
	return out

static func _clean() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var dir := DirAccess.open(DIR)
	if dir:
		for name in dir.get_files():
			dir.remove(name)
	SaveIO.use_dir(DIR)

# a main file with `main_text` in it and a good .bak holding {"coins": 111}
static func _scene(main_text, with_bak: bool) -> void:
	_clean()
	if with_bak:
		_put(SaveIO.BAK, JSON.stringify({"coins": 111, "stage_unlocked": 9, "version": 1, "rev": 4}))
	if main_text != null:
		_put(SaveIO.PATH, String(main_text))

static func _sample() -> Dictionary:
	return {"coins": 1234, "pilot_xp": 98765, "stage_unlocked": 17, "selected_elite": false, "name": "Rook",
		"hero": {"selected": "frost", "levels": {"rook": 12, "frost": 30}, "owned": ["rook", "frost"]},
		"stars": {"1": 3, "2": 2}, "energy_t": 1795000000, "ratio": 0.25}

static func run(quick: bool) -> Array:
	_fails = []
	_notes = []
	SaveIO.quiet = true
	var good := JSON.stringify(_sample())

	# 1. a normal round trip
	_clean()
	_expect(not SaveIO.exists(), "an empty folder is a new player")
	_expect(SaveIO.read().is_empty(), "a new player reads as {}")
	var a := _sample()
	_expect(SaveIO.write(a), "first write")
	var b := SaveIO.read()
	_expect(int(b.coins) == 1234 and int(b.pilot_xp) == 98765 and int(b.energy_t) == 1795000000, "whole numbers come back whole")
	_expect(is_equal_approx(float(b.ratio), 0.25) and String(b.name) == "Rook" and b.selected_elite == false, "other values come back")
	_expect(int(b.hero.levels.frost) == 30 and Array(b.hero.owned).size() == 2 and int(b.stars["2"]) == 2, "nested values come back")
	_expect(int(b.version) == SaveIO.VERSION and int(b.rev) == 1 and int(b.saved_at) > 0, "the stamps are in the save")
	_expect(not FileAccess.file_exists(SaveIO.TMP), "no temp file is left after a write")
	_notes.append("a whole number comes back from the file as %s" % ("an int" if typeof(b.coins) == TYPE_INT else "a FLOAT (every reader must use int())"))

	# 2. a write that changes nothing is skipped; a real change is written
	var w := SaveIO.writes
	_expect(SaveIO.write(b) and SaveIO.writes == w and SaveIO.skipped >= 1, "an unchanged save is not written again")
	b["coins"] = 1300
	_expect(SaveIO.write(b) and SaveIO.writes == w + 1 and int(SaveIO.read().coins) == 1300, "a changed save is written")
	_expect(not SaveIO.write({}), "an empty save is refused")
	_expect(int(SaveIO.read().coins) == 1300, "the refused write changed nothing")

	# 3. the .bak is the save from BEFORE, and is not replaced on every write
	_expect(FileAccess.file_exists(SaveIO.BAK) and int(JSON.parse_string(_cat(SaveIO.BAK)).coins) == 1234, "the .bak holds the previous save")
	var c := SaveIO.read()
	c["coins"] = 1400
	SaveIO.write(c)
	_expect(int(JSON.parse_string(_cat(SaveIO.BAK)).coins) == 1234, "the .bak is not rotated twice in a minute")
	SaveIO._rotated_ms = -1   # (a minute later)
	c["coins"] = 1500
	SaveIO.write(c)
	_expect(int(JSON.parse_string(_cat(SaveIO.BAK)).coins) == 1400, "the .bak rotates again after the wait")

	# 4. a page writes an OLD copy over a newer save: counted and named
	var page1 := SaveIO.read()
	var page2 := SaveIO.read()
	page2["crystals"] = 50
	SaveIO.write(page2)
	page1["selected_stage"] = 3
	SaveIO.write(page1)
	_expect(SaveIO.stale_writes == 1 and SaveIO.last_stale.contains("crystals"), "a stale write is noticed (%d, %s)" % [SaveIO.stale_writes, SaveIO.last_stale])

	# 5. a file cut short in the middle of a write
	_scene(good.substr(0, good.length() / 2), true)
	_expect(SaveIO.exists(), "cut file: there is a save")
	var r := SaveIO.read()
	_expect(int(r.get("coins", 0)) == 111 and SaveIO.recovered == "bak", "cut file: the .bak comes back")
	_expect(_broken_files().size() == 1, "cut file: the broken file is kept aside")
	_expect(int(JSON.parse_string(_cat(SaveIO.PATH)).coins) == 111, "cut file: the main file is whole again")
	r["coins"] = 222
	_expect(SaveIO.write(r) and int(SaveIO.read().coins) == 222 and _broken_files().size() == 1, "cut file: play goes on, the broken file stays")

	# 6. an empty file (0 bytes: the old writer's state between open and store)
	_scene("", true)
	_expect(SaveIO.exists() and int(SaveIO.read().get("coins", 0)) == 111, "empty file: the .bak comes back")
	_expect(_broken_files().is_empty(), "empty file: nothing worth keeping aside")

	# 7. garbage, and things that parse but are not a save
	for junk in [char(1) + char(2) + "garbage%%%{{{", "[1, 2, 3]", "\"hello\"", "12", "{}", "null"]:
		_scene(junk, true)
		_expect(SaveIO.exists() and int(SaveIO.read().get("coins", 0)) == 111, "not a save (%s): the .bak comes back" % junk.substr(0, 8))
		_expect(int(JSON.parse_string(_cat(SaveIO.PATH)).coins) == 111, "not a save (%s): the main file is whole again" % junk.substr(0, 8))

	# 8. the main file is gone, the .bak is good
	_scene(null, true)
	_expect(SaveIO.exists(), "missing main: there is a save")
	_expect(int(SaveIO.read().get("coins", 0)) == 111 and FileAccess.file_exists(SaveIO.PATH), "missing main: the .bak comes back")

	# 9. both broken: start fresh, but the broken save is NOT thrown away and NOT overwritten
	_scene(good.substr(0, 40), false)
	_put(SaveIO.BAK, "{\"coins\": 1")
	_expect(SaveIO.read().is_empty() and SaveIO.recovered == "lost", "both broken: a fresh start")
	var kept := _broken_files()
	_expect(kept.size() == 1 and _cat(DIR + String(kept[0]) if kept.size() == 1 else "") == good.substr(0, 40), "both broken: the broken save is kept, byte for byte")
	_expect(not SaveIO.exists(), "both broken: the pages see a new player")
	_expect(SaveIO.write({"coins": 5}) and int(SaveIO.read().coins) == 5 and _broken_files().size() == 1, "both broken: the new game saves beside the kept file")

	# 10. killed in the middle of a write: a half temp file is left, the main file is whole
	_scene(good, true)
	_put(SaveIO.TMP, good.substr(0, 60))
	_expect(int(SaveIO.read().coins) == 1234, "half temp file: the main save is read")
	var k := SaveIO.read()
	k["coins"] = 1235
	_expect(SaveIO.write(k) and int(SaveIO.read().coins) == 1235 and not FileAccess.file_exists(SaveIO.TMP), "half temp file: the next write goes through")
	#     killed between "temp finished" and "renamed": the temp file IS the newest save
	_scene(null, true)
	_put(SaveIO.TMP, JSON.stringify({"coins": 777, "rev": 9}))
	_expect(SaveIO.exists() and int(SaveIO.read().coins) == 777 and SaveIO.recovered == "tmp", "finished temp file, no main: the temp file is the save")
	#     a half temp file and no main: the .bak
	_scene(null, true)
	_put(SaveIO.TMP, good.substr(0, 60))
	_expect(int(SaveIO.read().get("coins", 0)) == 111, "half temp file, no main: the .bak comes back")

	# 11. a save from a newer build keeps its stamp; an old save gets today's
	_scene(JSON.stringify({"coins": 1, "version": 99}), false)
	var nv := SaveIO.read()
	nv["coins"] = 2
	SaveIO.write(nv)
	_expect(int(SaveIO.read().version) == 99, "a newer build's save keeps its version")
	_scene(JSON.stringify({"coins": 1}), false)
	_expect(int(SaveIO.read().version) == SaveIO.VERSION, "an old save is stamped")

	# 12. broken files do not pile up
	_clean()
	for i in 6:
		_put(SaveIO.PATH, "broken %d" % i)
		SaveIO.read()
	_expect(_broken_files().size() == SaveIO.KEEP_BROKEN, "only the newest %d broken files are kept (%d)" % [SaveIO.KEEP_BROKEN, _broken_files().size()])

	# 13. a reset on purpose takes the spare copies too
	_scene(good, true)
	SaveIO.wipe()
	_expect(not SaveIO.exists() and SaveIO.read().is_empty(), "wipe: a new player, the .bak does not come back")

	# 14. a big save (2 MB; the quick run 200 KB): still whole, and how long it takes
	_clean()
	var big := _sample()
	var filler := {}
	for i in (2000 if quick else 20000):
		filler["key_%d" % i] = {"n": i, "text": "abcdefghijklmnopqrstuvwxyz0123456789 abcdefghijklmnopqrstuvwxyz", "list": [i, i + 1, i + 2]}
	big["filler"] = filler
	var t0 := Time.get_ticks_msec()
	_expect(SaveIO.write(big), "big save: written")
	var t1 := Time.get_ticks_msec()
	var back := SaveIO.read()
	var t2 := Time.get_ticks_msec()
	var n_big: int = filler.size()
	_expect(Dictionary(back.get("filler", {})).size() == n_big and int(back.filler["key_%d" % (n_big - 1)].n) == n_big - 1, "big save: read back whole")
	_notes.append("big save: %d KB, write %d ms, read %d ms" % [FileAccess.get_size(SaveIO.PATH) / 1024, t1 - t0, t2 - t1])
	_put(SaveIO.PATH, _cat(SaveIO.PATH).substr(0, 100000))   # and cut short
	SaveIO._rotated_ms = -1
	big["coins"] = 1
	SaveIO.write(big)   # makes no .bak from the cut file
	_expect(not FileAccess.file_exists(SaveIO.BAK), "a cut file never becomes the .bak")

	# 15. a real save's size and timing, for the record
	if not quick:
		for src in ["res://tools/dev/save_rich.json", "res://tools/dev/save_trial.json"]:
			if not FileAccess.file_exists(src):
				continue
			_clean()
			var real = JSON.parse_string(FileAccess.get_file_as_string(src))
			if typeof(real) != TYPE_DICTIONARY:
				continue
			var u0 := Time.get_ticks_usec()
			for i in 20:
				real["coins"] = i
				SaveIO.write(real)
			var u1 := Time.get_ticks_usec()
			for i in 20:
				SaveIO.read()
			var u2 := Time.get_ticks_usec()
			_notes.append("%s: %d KB, write %.2f ms, read %.2f ms" % [src.get_file(), FileAccess.get_size(SaveIO.PATH) / 1024, (u1 - u0) / 20000.0, (u2 - u1) / 20000.0])

	_clean()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR))
	SaveIO.use_dir("user://")
	SaveIO.quiet = false
	return _fails
