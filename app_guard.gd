extends Node
# APP GUARD (2026-11-25, for the store build). One small node that is always there (project.godot [autoload]).
# It never changes the game's rules; it only looks after three things a phone does to a game:
#
#  1. THE SAVE. Every page writes the save file directly. If the phone dies in the middle of a write the file
#     is cut short, the next start reads nothing, and the player would silently begin again as a new player.
#     So at the start: a save that still reads is copied to skybound_save.bak; a save that no longer reads is
#     put back from that copy. The copy is refreshed whenever the app goes to the background.
#  2. THE ANDROID BACK BUTTON / GESTURE. (project.godot: quit_on_go_back is off.) In a fight it opens the
#     pause menu; with a sheet or pop-up open it closes that; on a page it goes back to Home; on Home a second
#     press within two seconds leaves the game.
#  3. THE APP GOING TO THE BACKGROUND in a fight (a call, the home button): the pause menu opens, so the
#     fight is not running the moment the player comes back.
#
# No other script refers to this node, so tools that run without autoloads work exactly as before.

const SAVE := "user://skybound_save.json"
const BAK := "user://skybound_save.bak"
const AGAIN_S := 2.0

var restored := false          # this start put the save back from the backup
var _back_ms := -100000        # when Back was last pressed on Home
var _toast_layer: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveIO.exists()   # first: a save that does not read is put right, and kept aside, before anything opens it (save_io.gd)
	guard_save()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()
	elif what == NOTIFICATION_APPLICATION_PAUSED or (what == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("mobile")):
		to_background()

# ------------------------------------------------------------------ 1. the save

static func reads(text: String) -> bool:
	if text.strip_edges() == "":
		return false
	var parser := JSON.new()   # (JSON.parse_string would print an engine error for a cut file)
	if parser.parse(text) != OK:
		return false
	var j = parser.data
	return typeof(j) == TYPE_DICTIONARY and not (j as Dictionary).is_empty()

# true when the save was put back from the backup
func guard_save() -> bool:
	if not FileAccess.file_exists(SAVE):
		return false   # a new player (never bring a backup back over a save that was deleted on purpose)
	var text := FileAccess.get_file_as_string(SAVE)
	if reads(text):
		_copy(text, BAK)
		return false
	if not FileAccess.file_exists(BAK):
		return false
	var bak := FileAccess.get_file_as_string(BAK)
	if not reads(bak):
		return false
	_copy(bak, SAVE)
	restored = true
	return true

func backup_now() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var text := FileAccess.get_file_as_string(SAVE)
	if reads(text):
		_copy(text, BAK)

func _copy(text: String, to: String) -> void:
	var out := FileAccess.open(to, FileAccess.WRITE)
	if out == null:
		return
	out.store_string(text)
	out.close()

# ------------------------------------------------------------------ 2. Back

func go_back() -> void:
	var sc := get_tree().current_scene
	if sc == null:
		return
	var path := String(sc.scene_file_path)
	if path.ends_with("battle.tscn"):
		_back_in_fight(sc)
		return
	if path.ends_with("hub.tscn") or path.ends_with("title.tscn"):
		if path.ends_with("hub.tscn") and _back_on_home(sc):
			return
		# Home with nothing open, or the title screen (title.gd): a second press within two seconds leaves
		var now := Time.get_ticks_msec()
		if now - _back_ms < int(AGAIN_S * 1000.0):
			backup_now()
			get_tree().quit()
		else:
			_back_ms = now
			toast("Press back again to leave")
		return
	# a page opened as its own scene (Settings, Campaign, Season, Research, Expedition ...)
	if close_top_sheet(sc):
		return
	UIKit.go(self, "res://hub.tscn")

# a fight: Back opens the pause menu, and closes it again; it never skips a card pick or an end screen
func _back_in_fight(b: Node) -> void:
	if bool(b.get("picking")) or bool(b.get("game_over")) or bool(b.get("stage_cleared")):
		return
	if b.has_method("_toggle_pause"):
		b.call("_toggle_pause")

# Home (hub.tscn hosts the five tabs as views inside itself): close a pop-up, then a sheet on the open
# page, then the page. False = Home itself is showing with nothing open.
func _back_on_home(hub: Node) -> bool:
	var pop = hub.get("_popup_layer")
	if pop != null and is_instance_valid(pop) and hub.has_method("_hide_panels"):
		hub.call("_hide_panels")
		return true
	var view = hub.get("_current_view")
	if view != null and is_instance_valid(view):
		if close_top_sheet(view):
			return true
		if hub.has_method("_on_nav_tap"):
			hub.call("_on_nav_tap", "NavBattle", "")
		return true
	return close_top_sheet(hub)

# The game's sheets and pop-ups are all built the same way: a full-screen Control whose FIRST child is a
# full-screen "dim" Button that closes it when tapped. Back taps that dim. True when one was closed.
static func close_top_sheet(host: Node) -> bool:
	for i in range(host.get_child_count() - 1, -1, -1):
		var layer := host.get_child(i) as Control
		if layer == null or not layer.visible or layer.is_queued_for_deletion() or layer.has_meta("closing") or layer.get_child_count() == 0:   # (a sheet sliding out: Back goes to the one under it)
			continue
		var dim: Button = null   # the first Control child: a BackBufferCopy may stand before the dim (review 2026-12-02: Back closed no pop-up)
		for ch in layer.get_children():
			if ch is Control:
				dim = ch as Button
				break
		if dim == null or dim.disabled or not dim.visible:
			continue
		if dim.anchor_right < 0.99 or dim.anchor_bottom < 0.99 or dim.anchor_left > 0.01 or dim.anchor_top > 0.01:
			continue
		if dim.pressed.get_connections().is_empty():
			continue
		dim.pressed.emit()
		return true
	return false

# ------------------------------------------------------------------ 3. to the background

func to_background() -> void:
	backup_now()
	var sc := get_tree().current_scene
	if sc == null or not String(sc.scene_file_path).ends_with("battle.tscn"):
		return
	if bool(sc.get("paused")) or bool(sc.get("picking")) or bool(sc.get("game_over")) or bool(sc.get("stage_cleared")):
		return
	if sc.has_method("_toggle_pause"):
		sc.call("_toggle_pause")

# ------------------------------------------------------------------ a one-line note at the bottom

func toast(text: String) -> void:
	if _toast_layer != null and is_instance_valid(_toast_layer):
		_toast_layer.queue_free()
	_toast_layer = CanvasLayer.new()
	_toast_layer.layer = 100
	add_child(_toast_layer)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.pill(Color(0.02, 0.04, 0.09, 0.95), 16, Vector2(18, 10)))
	p.add_child(UIKit.label(text, 13, UIKit.TEXT, HORIZONTAL_ALIGNMENT_CENTER))
	p.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_bottom = -120.0
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_layer.add_child(p)
	var layer := _toast_layer
	var tw := p.create_tween()
	tw.tween_interval(AGAIN_S - 0.3)
	tw.tween_property(p, "modulate:a", 0.0, 0.3)
	tw.tween_callback(layer.queue_free)
