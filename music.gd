class_name Music
extends RefCounted
# MUSIC (2026-11-10): two loops built by tools/make_music.gd, "menu" (calm) and "battle"
# (driving). One player lives under the tree's root, so the music carries across screens; asking
# for the track that is already playing does nothing, a different one fades over about a second.
# PLACEHOLDER until a real soundtrack exists. Save "music_on" (Settings), default on; it sits
# well under the sound effects (BASE_DB).
#   Music.play("menu") / Music.play("battle") / Music.apply_from(save) / Music.set_on(bool)

#   Music.duck(db, seconds): dips under a big sound and comes back.  Music.hush(db): stays low
#   (the result screen) until Music.unhush() or the next Music.play. Sfx calls these by itself.
# LEVEL (sound pass 2026-11-30, by measurement, not by ear): the files sit at about -15 dB RMS
# (peaks -2 dB); at BASE_DB the music plays near -33 dB, 8 dB under the quietest fight sounds
# (-25) and 18-22 dB under confirmations and alerts. It was -15 (music level with the shots).

const BASE_DB := -18.0
static var enabled := true
static var _player: AudioStreamPlayer = null
static var _track := ""
static var _hush := 0.0          # dB the music is held down by (the result screen)
static var _duck_tw: Tween = null
static var _swap_tw: Tween = null

static func _level() -> float:
	return BASE_DB - _hush

static func _live() -> bool:
	return enabled and _player != null and is_instance_valid(_player) and _player.is_inside_tree() and _player.playing

static func _swapping() -> bool:
	return _swap_tw != null and _swap_tw.is_valid() and _swap_tw.is_running()

static func _glide(to_db: float, secs: float) -> Tween:
	if _duck_tw != null and _duck_tw.is_valid():
		_duck_tw.kill()
	_duck_tw = _player.create_tween()
	_duck_tw.tween_property(_player, "volume_db", to_db, secs)
	return _duck_tw

# a short dip under a big sound: down fast, held for the sound, back up gently
static func duck(db: float, secs: float) -> void:
	if not _live() or _swapping():
		return
	var tw := _glide(_level() - absf(db), 0.08)
	tw.tween_interval(clampf(secs * 0.7, 0.15, 2.5))
	tw.tween_property(_player, "volume_db", _level(), 0.6)

static func hush(db: float) -> void:
	_hush = absf(db)
	if _live() and not _swapping():
		_glide(_level(), 0.4)

static func unhush() -> void:
	if _hush == 0.0:
		return
	_hush = 0.0
	if _live() and not _swapping():
		_glide(_level(), 1.0)

static func apply_from(save: Dictionary) -> void:
	set_on(bool(save.get("music_on", true)))

static func set_on(on: bool) -> void:
	enabled = on
	if not on and _player != null and is_instance_valid(_player):
		_player.stop()
		_track = ""

static func _ensure() -> bool:
	if _player != null and is_instance_valid(_player):
		return _player.is_inside_tree()
	var loop := Engine.get_main_loop()
	if not (loop is SceneTree) or (loop as SceneTree).root == null:
		return false
	_player = AudioStreamPlayer.new()
	_player.name = "MusicPlayer"
	_player.bus = "Master"
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	(loop as SceneTree).root.add_child.call_deferred(_player)
	return false

static func play(track: String) -> void:
	if not enabled:
		return
	var ready := _ensure()
	if track == _track and ready and _player.playing:
		unhush()
		return
	_hush = 0.0
	if _duck_tw != null and _duck_tw.is_valid():
		_duck_tw.kill()
	var path := "res://music/%s.wav" % track
	if not ResourceLoader.exists(path):
		return
	var st: AudioStreamWAV = load(path)
	if st == null:
		return
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_begin = 0
	st.loop_end = st.data.size() / 2 if st.format == AudioStreamWAV.FORMAT_16_BITS else int(st.get_length() * st.mix_rate)
	_track = track
	if not ready:   # the player joins the tree at the end of this frame: start it then
		_player.stream = st
		_player.volume_db = BASE_DB
		_player.ready.connect(func(): _player.play(), CONNECT_ONE_SHOT)
		return
	if _player.playing:   # fade the old one down, swap, fade up
		if _swap_tw != null and _swap_tw.is_valid():
			_swap_tw.kill()
		var tw := _player.create_tween()
		_swap_tw = tw
		tw.tween_property(_player, "volume_db", -50.0, 0.5)
		tw.tween_callback(func():
			_player.stream = st
			_player.play())
		tw.tween_property(_player, "volume_db", BASE_DB, 0.7)
	else:
		_player.stream = st
		_player.volume_db = BASE_DB
		_player.play()
