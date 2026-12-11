class_name SaveIO
extends RefCounted
# THE ONE DOOR TO THE SAVE FILE (2026-11-30, for the store build; REVIEW-save-safety.md).
# The whole game is one JSON file. Every script that reads or writes it comes through here:
#
#   SaveIO.exists()  -> is there a save (it first puts a lost one back from the spare copies)
#   SaveIO.read()    -> the save as a Dictionary ({} = a new player)
#   SaveIO.write(d)  -> true when d is safely on disk
#   SaveIO.wipe()    -> a new player on purpose (the Settings / dev reset)
#   SaveIO.backup()  -> the save as it is now becomes the .bak, the same safe way (AppGuard: at start, to the background)
#
# WRITE: the text goes to skybound_save.tmp first, is checked, and only then takes the place of the real
#   file by a rename. A phone that dies in the middle leaves the old save whole. Before that, at most once
#   every ROTATE_S seconds, the save that was there becomes skybound_save.bak (the previous good one).
#   A write that would change nothing is skipped (no flash wear).
# READ: the main file; if it is missing, empty, cut short or not a save: the finished .tmp (a write that was
#   killed just before the rename), then the .bak (then backup()'s finished .bak.tmp). A file that does not read is never overwritten: it is
#   moved aside as skybound_save.broken-<unix time> (the newest KEEP_BROKEN are kept).
# STAMPS written into the save: "version" (VERSION, for _migrate), "rev" (one up with every real write;
#   it shows a page writing an OLD copy over a newer one: stale_writes), "saved_at" (unix seconds; cloud.gd reads it).
#
# No autoload, no node, no signals: static only, so the tools that run from --script work the same.

static var PATH := "user://skybound_save.json"
static var BAK := "user://skybound_save.bak"
static var TMP := "user://skybound_save.tmp"
static var BAK_TMP := "user://skybound_save.bak.tmp"   # backup()'s own temp file (a finished one is a good spare too)
static var BROKEN := "user://skybound_save.broken-"
const VERSION := 8          # (2 = rarity and stars apart, 3 = the hero part line, 4 = parts start early, 5 = shard unlocks, 6 = Recruit Beacons, 2026-12-04; 7 = the old weapon price noted on a save dev465-dev470 already brought over, 2026-12-05; 8 = spare shards past red 5 into Star Dust, 2026-12-05) raise it when the save's SHAPE changes, and add the step to _migrate
const ROTATE_S := 60.0      # the .bak is at least this much older than the newest write of a session
const KEEP_BROKEN := 3

# what happened, for tests, a debug line or a later "your save was restored" note
static var recovered := ""      # "" | "tmp" | "bak" | "lost" (both copies unreadable: started fresh, the files kept aside)
static var writes := 0          # real writes this session
static var skipped := 0         # writes that changed nothing
static var failed := 0          # writes that could not be made (disk full...): the old save stayed
static var stale_writes := 0    # a dictionary read BEFORE somebody else's write was written over it
static var last_stale := ""     # which keys that newer write had changed, for hunting the page that does it
static var quiet := false        # tests: no debug line for a stale write

static var _rev := 0            # "rev" of the save on disk, as last read or written here
static var _saved_at := 0
static var _disk := ""          # the text on disk as last read or written here
static var _canon := ""         # _disk as a reader gets it back and writes it again (whole numbers come back as 5.0), made when first needed
static var _sig := ""           # main's size + time when _disk was taken (somebody else wrote = no match)
static var _rotated_ms := -1
static var _gave_up := false    # nothing readable anywhere: do not try again on every call
static var _cache: Dictionary = {}   # the dictionary _disk parses to (read hands out deep copies of it)
static var _backed := ""        # the text backup() last put in the .bak ("" = unknown: the .bak changed since)
# SAME-FRAME MEMO (night round 6): a page asks for the save dozens of times while it builds (Heroes 49 reads,
# Home 18), and each ask went to the disk. In the game only SaveIO.write changes the file (nothing else opens
# it for writing) and a real write empties _cache, so a second ask in the same frame is handed a copy of the
# last read. Test tools write the file themselves, so the memo is off while a --script tool runs, unless it
# is started with SAVEIO_MEMO=1 (the menu probe, to measure it).
static var _memo_f := -1
static var _memo_on := -1      # -1 = not decided yet, 0 off, 1 on

# ------------------------------------------------------------------ the four calls

static func exists() -> bool:
	if _memo_hit():
		return true
	if FileAccess.file_exists(PATH):
		if _disk != "" and _sig == _stat():
			return true   # the file read or written here last: known good
		read()   # look at it NOW, before the caller opens it: a file that does not read is put right first
	elif not _gave_up and (FileAccess.file_exists(BAK) or FileAccess.file_exists(TMP) or FileAccess.file_exists(BAK_TMP)):
		read()   # the main file is gone but a spare is there: put it back
	return FileAccess.file_exists(PATH)

static func read() -> Dictionary:
	if _memo_hit():
		return _cache.duplicate(true)
	var text := _text(PATH)
	if text != "" and text == _disk and not _cache.is_empty():
		_sig = _stat()
		_memo_f = Engine.get_process_frames()
		return _cache.duplicate(true)   # the same text as last parsed: a copy, no JSON parse (2026-12-02 perf audit)
	var d = _parse(text)
	if d == null:
		d = _recover(text)
		text = _text(PATH)
	var out: Dictionary = d
	_rev = int(_num(out.get("rev", 0)))
	_saved_at = int(_num(out.get("saved_at", 0)))
	_disk = text
	_canon = ""
	_sig = _stat()
	var m := _migrate(out)
	_cache = m.duplicate(true)
	_memo_f = Engine.get_process_frames()
	return m

# the memo is good: read in this frame, nothing written since (a write empties _cache or clears _memo_f)
static func _memo_hit() -> bool:
	if _memo_f != Engine.get_process_frames() or _cache.is_empty():
		return false
	if _memo_on < 0:
		var ml := Engine.get_main_loop()
		_memo_on = 1 if (ml == null or ml.get_script() == null or OS.get_environment("SAVEIO_MEMO") == "1") else 0
	return _memo_on == 1

static func write(d: Dictionary) -> bool:
	_memo_f = -1
	if d.is_empty():
		return false   # an empty save is never a real save: it is what a failed read looks like
	var came := int(_num(d.get("rev", -1))) if d.has("rev") else -1
	d["version"] = maxi(int(_num(d.get("version", 0))), VERSION)
	# SPARE SHARDS BECOME STAR DUST WHEN THEY ARRIVE (the beacon bundle, 2026-12-05): shards reach a hero from many places
	# (fights, beacons, the Forge, quests, the 30-day track); every one of them is saved through here, so a hero at red 5
	# never keeps a pile he cannot use (Beacons.settle_spare; nothing happens below red 5)
	Beacons.settle_spare(d)
	WeaponSteps.mark_fit(d)   # (decision 10.g: the once-only mark of WeaponSteps.settle_fit, see _migrate)
	if came == _rev and _disk != "" and _sig == _stat():
		d["rev"] = _rev
		d["saved_at"] = _saved_at
		var cand := JSON.stringify(d)
		if cand != _disk and _canon == "":
			var on_disk = _parse(_disk)
			if on_disk != null:
				on_disk["rev"] = _rev
				on_disk["saved_at"] = _saved_at
				if on_disk.has("version"):
					on_disk["version"] = int(_num(on_disk["version"]))
				_canon = JSON.stringify(on_disk)
		if cand == _disk or cand == _canon:
			skipped += 1
			return true
	if came >= 0 and came < _rev and _sig == _stat():
		_note_stale(d)
	d["rev"] = _rev + 1
	d["saved_at"] = int(Time.get_unix_time_from_system())
	var text := JSON.stringify(d)
	if not _commit(text, true):
		d["rev"] = came if came >= 0 else _rev
		failed += 1
		return false
	_rev += 1
	_saved_at = int(d["saved_at"])
	_cache = {}   # (the next read parses the new text once)
	_disk = text
	_canon = ""
	_sig = _stat()
	_gave_up = false
	writes += 1
	return true

# THE SPARE COPY ON PURPOSE (AppGuard: at start and when the app goes to the background; 2026-12-02 sweep). It was a
# plain write straight into the .bak, so a phone that died or a full disk in that instant left a cut .bak where the
# good one had been. Now only a save that reads is copied, and the same safe way as a save (a temp file, checked,
# then renamed over the .bak); the same copy twice in a row is skipped. True = the .bak holds the save as it is now.
static func backup() -> bool:
	var text := _text(PATH)
	if text == "":
		return false
	if text == _backed and FileAccess.file_exists(BAK):
		return true
	var known: bool = text == _disk and _sig == _stat()   # the file read or written here last: known good
	if not known and _parse(text) == null:
		return false   # never a copy of a file that does not read (the next read puts it right)
	if not _write_checked(text, BAK_TMP):
		return false   # (the old .bak is untouched)
	if not _move(BAK_TMP, BAK):
		return false   # (the finished temp file stays: a reader takes it as a spare)
	_backed = text
	return true

# a new player ON PURPOSE: the save and its spare copies go (files kept aside as broken stay)
static func wipe() -> void:
	_cache = {}
	for p in [PATH, BAK, TMP, BAK_TMP]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	_rev = 0
	_saved_at = 0
	_disk = ""
	_canon = ""
	_sig = ""
	_rotated_ms = -1
	_backed = ""
	recovered = ""

# TESTS ONLY (tools/dev/save_check.gd): work in another folder, so a check never touches a real save.
# use_dir("user://") puts it back.
static func use_dir(dir: String) -> void:
	PATH = dir + "skybound_save.json"
	BAK = dir + "skybound_save.bak"
	TMP = dir + "skybound_save.tmp"
	BAK_TMP = dir + "skybound_save.bak.tmp"
	BROKEN = dir + "skybound_save.broken-"
	_rev = 0
	_saved_at = 0
	_disk = ""
	_canon = ""
	_sig = ""
	_rotated_ms = -1
	_backed = ""
	_cache = {}
	_gave_up = false
	recovered = ""
	writes = 0
	skipped = 0
	failed = 0
	stale_writes = 0
	last_stale = ""

# ------------------------------------------------------------------ the future

# THE ONE PLACE an old save is brought up to today's shape. Version 1 = the save exactly as it was before
# the stamp existed, so there is nothing to do yet. A later change adds:  if v < 2: _to_v2(d)  and so on,
# in order. A save from a NEWER build (v > VERSION) is left alone and keeps its own stamp.
static func _migrate(d: Dictionary) -> Dictionary:
	var v := int(_num(d.get("version", 0)))
	WeaponSteps.settle_fit(d)   # (decision 10.g, once, by its own flag: a hand-filled Lv.14-19 weapon gets its third shape; not a version step, it waits for chips.gd)
	if v >= VERSION or d.is_empty():
		return d
	if v < 2:   # RARITY AND STARS APART (HERO-PROGRESSION-PLAN.md section 12): every hero keeps his star
		if Heroes.convert_stars(d):
			d["hp_convert"] = 1   # an old save brought over (later steps: welcome part stock, one free open-10)
	if v < 3 and int(_num(d.get("hp_convert", 0))) > 0:   # THE HERO PART LINE (plan section 12): Prime Coils -> Hero Cores, a welcome stock
		Heroes.welcome_parts(d)
	if v < 4:   # PARTS START EARLY changed the weapon price: note what each weapon's levels were bought at (a reset pays that back)
		Arsenal.note_old_save(d)
	if v < 4 and int(_num(d.get("hp_convert", 0))) > 0:   # PARTS START EARLY (plan section 12): the welcome stock of the weapon, drone and base lines
		Materials.welcome_lines(d)
	if v < 5:   # SHARD UNLOCKS (plan section 12): shards of heroes you do not own start at 0; a 30-day track under way keeps its whole hero
		Heroes.convert_unlocks(d)
		Monthly.convert_keep(d)
	if v < 6:   # RECRUIT BEACONS (plan section 12): a save brought over gets one free open-10 (ten beacons), once
		Beacons.convert_save(d)
	# THE OLD WEAPON PRICE, LATE (second look 2026-12-05): the v < 4 step above came after dev465, which had already
	# brought Rudy's save (and any dev462 save) over to version 6 without it, so their weapon levels were priced at
	# today's list on a reset. A save brought over by the hero-progression steps ("hp_convert") that skipped that step
	# has its weapon levels noted now as bought at the old price. (The levels bought in the day or so it ran dev465-
	# dev470 are counted as old-priced too: there is no record of which those were. note_old_paid keeps the higher
	# level, so a save that did run the v < 4 step is not changed.) A save started on dev465 or later has no
	# "hp_convert": every level it holds paid today's price, nothing is noted.
	if v >= 4 and v < 7 and int(_num(d.get("hp_convert", 0))) > 0:
		Arsenal.note_old_save(d)
	if v < 8:   # STAR DUST (the beacon bundle, 2026-12-05): a hero already past his top star has his spare shards turned
		Beacons.settle_spare(d)   # into Star Dust once, 3 to 1 (the shards it takes are gone: nothing is paid twice)
	# if v < 9: _to_v9(d)
	d["version"] = VERSION
	return d

# ------------------------------------------------------------------ inside

static func _num(v) -> float:
	return float(v) if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else 0.0

static func _text(p: String) -> String:
	if not FileAccess.file_exists(p):
		return ""
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()

# a save that reads: a dictionary with something in it. Anything else = null.
static func _parse(text: String):
	if text.length() < 2 or text.strip_edges() == "":
		return null
	var parser := JSON.new()   # (JSON.parse_string prints an engine error for a cut file)
	if parser.parse(text) != OK:
		return null
	var j = parser.data
	if typeof(j) != TYPE_DICTIONARY or (j as Dictionary).is_empty():
		return null
	return j

static func _stat() -> String:
	if not FileAccess.file_exists(PATH):
		return ""
	return "%d:%d" % [FileAccess.get_modified_time(PATH), FileAccess.get_size(PATH)]

static func _abs(p: String) -> String:
	return ProjectSettings.globalize_path(p)

# from -> to, also when `to` is already there (Android and iOS swap the two in one step; Windows may not)
static func _move(from: String, to: String) -> bool:
	if DirAccess.rename_absolute(_abs(from), _abs(to)) == OK:
		return true
	if FileAccess.file_exists(to):
		DirAccess.remove_absolute(_abs(to))
	return DirAccess.rename_absolute(_abs(from), _abs(to)) == OK

# text -> a temp file, flushed and checked for its full size. False = it did not take (and the temp file is gone).
static func _write_checked(text: String, tmp: String) -> bool:
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok or FileAccess.get_size(tmp) != text.to_utf8_buffer().size():
		DirAccess.remove_absolute(_abs(tmp))
		return false
	return true

# text -> the temp file, checked -> the real file. False = nothing was changed.
static func _commit(text: String, rotate: bool) -> bool:
	if not _write_checked(text, TMP):
		return false
	if rotate:
		var now := Time.get_ticks_msec()
		if (_rotated_ms < 0 or now - _rotated_ms >= int(ROTATE_S * 1000.0)) and FileAccess.file_exists(PATH):
			var good := _disk != "" and _sig == _stat()   # the file is the one read or written here: known good
			if good or _parse(_text(PATH)) != null:
				_move(PATH, BAK)   # (a reader that lands between the two renames finds the finished .tmp)
				_rotated_ms = now
				_backed = ""
	if _move(TMP, PATH):
		return true
	# the rename is refused (it should not be): write the file the plain way, better than not saving
	var g := FileAccess.open(PATH, FileAccess.WRITE)
	if g == null:
		return false
	g.store_string(text)
	g.close()
	return true

# the main file does not read. Take the newest spare that does; keep what is broken; never overwrite it.
static func _recover(main_text: String) -> Dictionary:
	var keep := FileAccess.file_exists(PATH) and main_text.strip_edges().length() > 2   # an empty file or "{}" holds nothing to keep
	for src in [TMP, BAK, BAK_TMP]:   # (BAK_TMP: a finished copy of backup() that a death kept from its rename)
		var t := _text(src)
		var c = _parse(t)
		if c == null:
			continue
		if keep:
			_aside(PATH)
		if src == TMP:
			_move(TMP, PATH)
		else:
			_commit(t, false)
		recovered = "tmp" if src == TMP else "bak"
		return c
	if keep:
		_aside(PATH)
		recovered = "lost"
	elif FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(_abs(PATH))   # an empty file: the same as none
	_gave_up = true
	return {}

static func _aside(p: String) -> void:
	var to := BROKEN + str(int(Time.get_unix_time_from_system()))
	var n := 0
	while FileAccess.file_exists(to if n == 0 else "%s-%d" % [to, n]):
		n += 1
	var dest: String = to if n == 0 else "%s-%d" % [to, n]
	if not _move(p, dest):   # it will not move (held open): copy it, byte for byte
		var out := FileAccess.open(dest, FileAccess.WRITE)
		if out:
			out.store_buffer(FileAccess.get_file_as_bytes(p))
			out.close()
	var dir := DirAccess.open(PATH.get_base_dir())
	if dir == null:
		return
	var old: Array = []
	for name in dir.get_files():
		if String(name).begins_with(BROKEN.get_file()):
			old.append(String(name))
	old.sort()   # the unix time in the name sorts oldest first
	while old.size() > KEEP_BROKEN:
		dir.remove(String(old.pop_front()))

# the same page read the save, somebody else wrote it, and now the page writes its old copy back:
# whatever the other write changed is lost. Not stopped (the page may be right), but counted and named.
static func _note_stale(d: Dictionary) -> void:
	stale_writes += 1
	var now = _parse(_disk)
	var lost: Array = []
	if now != null:
		for k in (now as Dictionary):
			if k in ["rev", "saved_at", "version"]:
				continue
			if not d.has(k) or JSON.stringify(d[k]) != JSON.stringify(now[k]):
				lost.append(String(k))
	last_stale = ", ".join(lost)
	if OS.is_debug_build() and not quiet and not lost.is_empty():
		print("SaveIO: an older copy of the save was written over a newer one; keys put back to old values: ", last_stale)
