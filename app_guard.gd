extends Node
# APP GUARD (2026-11-25, for the store build). One small node that is always there (project.godot [autoload]).
# It never changes the game's rules; it only looks after three things a phone does to a game:
#
#  1. THE SAVE. At the start SaveIO.exists() puts a save that no longer reads back from its spare copies (and
#     keeps the broken file aside); then the save that reads is copied to skybound_save.bak. The copy is
#     refreshed whenever the app goes to the background. Both copies go through SaveIO.backup(): a temp file,
#     checked, then renamed over the .bak (2026-12-02 sweep: it was a plain write, so a phone that died or a
#     full disk in that instant left a cut .bak where the good one had been).
#  2. THE ANDROID BACK BUTTON / GESTURE. (project.godot: quit_on_go_back is off.) In a fight it opens the
#     pause menu; with a sheet or pop-up open it closes that; on a page it goes back to Home; on Home a second
#     press within two seconds leaves the game.
#  3. THE APP GOING TO THE BACKGROUND in a fight (a call, the home button): the pause menu opens, so the
#     fight is not running the moment the player comes back.
#
# No other script refers to this node, so tools that run without autoloads work exactly as before.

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

# true when this start put the save back from a spare copy (SaveIO.exists(), just before, did the putting back,
# the safe way); then the spare copy is refreshed from the save that reads. A new player has no save: nothing to copy.
func guard_save() -> bool:
	restored = SaveIO.recovered == "tmp" or SaveIO.recovered == "bak"
	SaveIO.backup()
	return restored

func backup_now() -> void:
	SaveIO.backup()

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
	if sc.has_method("app_back"):   # a page with its own Back (the Beacon Platform: skip the reveal, close the row)
		sc.call("app_back")
		return
	elif sc.has_method("phone_back"):   # a page that names where Back goes (a mode's page: back to Modes)
		sc.call("phone_back")
		return
	UIKit.go(self, "res://hub.tscn")

# a fight: Back opens the pause menu, and closes it again; it never skips a card pick or an end screen
func _back_in_fight(b: Node) -> void:
	if bool(b.get("game_over")) or bool(b.get("stage_cleared")):
		# a sheet opened ON the end card (the loot pod's list, first-hour fixes (f)) closes; the card itself stays
		var ep = b.get("_end_panel")
		if ep is Control and is_instance_valid(ep) and (ep as Control).visible:
			var sh := (ep as Control).get_node_or_null("SheetHost")   # (battle.gd _end_sheet_host)
			if sh != null:
				close_top_sheet(sh)
		return
	if bool(b.get("picking")):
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
		# A LAYER WITH ITS OWN BACK (night round 4): a full-screen page or moment that is not a dim-first sheet (the
		# weapon page, an unlock moment, the pod opening, Home's menu drop-down) names what Back does with
		# set_meta("back", callable). A sheet open INSIDE it closes first.
		if layer.has_meta("back"):
			if close_top_sheet(layer):
				return true
			var cb = layer.get_meta("back")
			if cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call()
				return true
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
