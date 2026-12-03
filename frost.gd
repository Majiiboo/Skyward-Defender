class_name Frost
extends Node
# THE FROZEN BLUR (MOTION-STANDARD.md 2.3 "Sheet / drawer", 3.1, phase 4). The frosted page behind every sheet and
# pop-up. Before: each dim read a fresh copy of the whole screen (a BackBufferCopy) and blurred it with ten taps,
# EVERY frame it was up, which is why phones had the plain tint only. Now the page behind is photographed ONCE when
# the dim shows, shrunk to a quarter on each side and blurred there in a few Kawase passes (frost_kawase.gdshader),
# and the dim (frost_dim.gdshader) only lays that still picture under its tint: one texture read a pixel a frame.
# How much frost shows comes from the dim's own opacity, so it rises with the sheet and fades with a dialog.
#
#   Frost.attach(dim)     the dim (a ColorRect or a full-screen Button) wears the frost from now on; UIKit.surface()
#                         and the surface hook call it for every blurred dim
#
# The picture is the frame drawn just before the dim appeared: the passes are SubViewports, drawn in the same frame
# as the dim but BEFORE the screen itself, so they read the screen's last picture (measured: a page turned from red to
# green in the frame the dim was made shows red in the frost), never the pop-up itself. It is taken again each time
# the dim is shown, and its pictures are let go when the dim is hidden or freed. The passes are nested inside one
# another (the innermost draws first), each drawn once (UPDATE_ONCE) and then idle: no cost while the sheet is up.
# Off in battery saver (Perf.lite) and headless: the dim is the plain tint.

const DOWN := 4                     # the picture is the screen's pixels / DOWN on each side ("quarter size")
const REF_W := 240.0                # the passes below are tuned for a picture this wide: wider pictures spread further
const PASSES: Array[float] = [1.5, 2.5, 3.5]   # Kawase offsets in texels (at REF_W)
const SHADER_DIM := preload("res://frost_dim.gdshader")
const SHADER_PASS := preload("res://frost_kawase.gdshader")

static var captures := 0            # pictures taken since start (tools/dev/motion_probe.gd, smoke)
static var last_build_ms := 0.0     # main-thread time to set the last one up (the GPU work is in the same frame's drawing)
static var live := 0                # frosts holding pictures now

var target: CanvasItem
var mat: ShaderMaterial
var _vps: Array[SubViewport] = []

static func enabled() -> bool:
	return UIKit.DIM_BLUR and not Perf.lite() and DisplayServer.get_name() != "headless"

# give `ctl` (a dim) the frozen blur; returns its Frost (the same one when called again)
static func attach(ctl: CanvasItem) -> Frost:
	if ctl == null or not is_instance_valid(ctl):
		return null
	if ctl.has_meta("frost"):
		var old: Variant = ctl.get_meta("frost")
		if is_instance_valid(old):
			ctl.material = (old as Frost).mat
			return old as Frost
	var f := Frost.new()
	f.name = "Frost"
	f.target = ctl
	f.mat = ShaderMaterial.new()
	f.mat.shader = SHADER_DIM
	f.mat.set_shader_parameter("ready", 0.0)
	ctl.material = f.mat
	ctl.set_meta("frost", f)
	ctl.add_child(f, false, Node.INTERNAL_MODE_BACK)   # (internal: a dim's own children are not looked through)
	return f

func _ready() -> void:
	target.visibility_changed.connect(_vis)
	_vis()

func _exit_tree() -> void:
	_drop()

func _vis() -> void:
	if not is_instance_valid(target) or not is_inside_tree():
		return
	if target.is_visible_in_tree():
		if _vps.is_empty():
			_build()
	else:
		_drop()

# A NEW DIM OVER ONE THAT IS GOING, IN THE SAME FRAME (review of phase 4): one sheet or pick closed and the next opened
# at once (Home's "Change picture", a pick owed right after a pick, a pick refreshed, an Expedition sheet replacing
# another). The frame before still shows the old one fully open, so a new picture would freeze it behind the new
# sheet for its whole life. The new dim shares the going one's picture instead (the page behind it, taken when it
# opened): the picture of a dim let go in THIS frame, or of one whose layer started closing or was freed this frame.
# Checked when the dim is shown and once more just before this frame is drawn (the old one may close after the new
# one is built, in the same frame).
static var _holders: Array = []     # every Frost holding a picture
static var _refs: Dictionary = {}   # a chain (its first pass's id) -> how many dims show it
static var _recent: Array[SubViewport] = []   # the chain let go last ...
static var _recent_frame := -1                # ... in this process frame

var _built_frame := -1              # the frame this one took a NEW picture (the check before drawing)

static func _now() -> int:
	return int(Engine.get_process_frames())

static func _key(chain: Array[SubViewport]) -> int:
	return chain[0].get_instance_id() if not chain.is_empty() and is_instance_valid(chain[0]) else 0

# is this dim on its way out in this very frame (its layer closing since this frame, or freed)?
func _going_now() -> bool:
	if not is_instance_valid(target) or not target.is_inside_tree() or target.is_queued_for_deletion() or is_queued_for_deletion():
		return true
	var n: Node = target
	var now := _now()
	while n != null:
		if n.is_queued_for_deletion():
			return true
		if n.has_meta("closing") and int(n.get_meta("closing_frame", -2)) == now:
			return true
		n = n.get_parent()
	return false

# the picture a dim built now should share (empty: take a new one)
func _donor() -> Array[SubViewport]:
	var none: Array[SubViewport] = []
	for o in _holders:
		var f: Frost = o as Frost
		if f == null or not is_instance_valid(f) or f == self or f._vps.is_empty() or f._vps == _vps:
			continue
		if f._going_now():
			return f._vps
	if _recent_frame == _now() and not _recent.is_empty() and is_instance_valid(_recent[0]) and _idle.has(_recent):
		return _recent
	return none

func _show(chain: Array[SubViewport]) -> void:
	_vps = chain
	var k := _key(chain)
	_refs[k] = int(_refs.get(k, 0)) + 1
	if not _holders.has(self):
		_holders.append(self)
	mat.set_shader_parameter("frost_tex", chain[chain.size() - 1].get_texture())
	mat.set_shader_parameter("ready", 1.0)
	live += 1

func _share(chain: Array[SubViewport]) -> void:
	if _idle.has(chain):   # (let go this frame and waiting in the pool: taken back as it is, not drawn again)
		_idle.erase(chain)
	_show(chain)

func _build() -> void:
	var t0 := Time.get_ticks_usec()
	var shared := _donor()
	if not shared.is_empty():
		_share(shared)
		return
	var chain := _borrow(get_tree())
	if chain.is_empty():
		return
	for vp in chain:
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE   # (drawn in this frame, before the screen: its last picture)
	_show(chain)
	_built_frame = _now()
	captures += 1
	last_build_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	if not RenderingServer.frame_pre_draw.is_connected(_late_check):
		RenderingServer.frame_pre_draw.connect(_late_check, CONNECT_ONE_SHOT)

# just before this frame is drawn: a sheet that closed AFTER this dim was built (same frame) gives its picture still
func _late_check() -> void:
	if not is_instance_valid(target) or _vps.is_empty() or _built_frame != _now():
		return
	var shared := _donor()
	if shared.is_empty():
		return
	_drop(false)   # (its own new picture would have the old sheet in it: back to the pool undrawn, not kept as "let go")
	_share(shared)

func _drop(keep_recent: bool = true) -> void:
	if _vps.is_empty():
		return
	live = maxi(live - 1, 0)
	_holders.erase(self)
	if mat != null:
		mat.set_shader_parameter("ready", 0.0)
		mat.set_shader_parameter("frost_tex", null)
	var chain := _vps
	_vps = []
	_built_frame = -1
	var k := _key(chain)
	var n: int = int(_refs.get(k, 1)) - 1
	if n > 0:
		_refs[k] = n
		return   # another dim still shows it
	_refs.erase(k)
	_give_back(chain)
	if keep_recent:
		_recent = chain
		_recent_frame = _now()

# take over the picture of a dim that is going (a drawer replaced by another one in place: the page behind did not
# change, and a new picture now would have the old drawer in it)
func adopt(from: Frost) -> void:
	if from == null or not is_instance_valid(from) or from._vps.is_empty() or from == self or from._vps == _vps:
		return
	var chain := from._vps
	_refs[_key(chain)] = int(_refs.get(_key(chain), 0)) + 1   # (held while the two swap)
	from._drop(false)
	_drop(false)
	_share(chain)
	_refs[_key(chain)] = int(_refs.get(_key(chain), 1)) - 1

# is the picture in use (tests)
func holding() -> bool:
	return not _vps.is_empty()

# ------------------------------------------------------------------ the passes, kept for the next sheet
# A chain of passes is made once and kept: a sheet borrows one when it opens and gives it back when it goes (making
# one costs about 0.6 ms of nodes and materials; borrowing one, nothing). They live under the Motion node, idle
# (UPDATE_DISABLED: nothing drawn) until borrowed. At most POOL_IDLE wait unused; more are freed.
const POOL_IDLE := 2
static var _idle: Array = []        # chains (Array[SubViewport]) waiting

static func _home_node(tree: SceneTree) -> Node:
	var mo: Node = tree.root.get_node_or_null("Motion")
	return mo if mo != null else tree.root

static func _cap(tree: SceneTree) -> Vector2i:
	var src_px := Vector2(tree.root.size)
	return Vector2i(maxi(int(src_px.x / DOWN), 8), maxi(int(src_px.y / DOWN), 8))

static func _borrow(tree: SceneTree) -> Array[SubViewport]:
	var none: Array[SubViewport] = []
	if tree == null or tree.root.size.x < 8 or tree.root.size.y < 8:
		return none
	var cap := _cap(tree)
	while not _idle.is_empty():
		var c: Array[SubViewport] = _idle.pop_back()
		if c.is_empty() or not is_instance_valid(c[0]):
			continue
		if c[0].size == cap:
			return c
		_free_chain(c)   # (the window changed size: a new one)
	return _make(tree, cap)

static func _give_back(chain: Array[SubViewport]) -> void:
	if chain.is_empty() or not is_instance_valid(chain[0]):
		return
	for vp in chain:
		if is_instance_valid(vp):
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_idle.append(chain)   # (the newest stays: a dim shown in this same frame may share its picture, _donor)
	while _idle.size() > POOL_IDLE:
		var old: Array[SubViewport] = _idle.pop_front()
		_free_chain(old)

static func _free_chain(chain: Array[SubViewport]) -> void:
	var outer: SubViewport = chain[chain.size() - 1] if not chain.is_empty() else null
	if outer != null and is_instance_valid(outer):
		outer.queue_free()

# the outermost SubViewport is the last pass; each holds the one before it (inner viewports draw first)
static func _make(tree: SceneTree, cap: Vector2i) -> Array[SubViewport]:
	var k := float(cap.x) / REF_W
	var chain: Array[SubViewport] = []
	var parent: Node = _home_node(tree)
	for i in range(PASSES.size(), -1, -1):   # last pass .. 0 (0 = the shrink from the screen)
		var vp := SubViewport.new()
		vp.name = "FrostPass%d" % i
		vp.set_meta("frost", true)   # (Motion: not a fight preview, it never keeps the screen awake)
		vp.size = cap
		vp.transparent_bg = false
		vp.disable_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		parent.add_child(vp)
		chain.push_front(vp)
		parent = vp
	for i in chain.size():
		var vp := chain[i]
		var tr := TextureRect.new()
		tr.texture = tree.root.get_texture() if i == 0 else chain[i - 1].get_texture()
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tr.position = Vector2.ZERO
		tr.size = Vector2(cap)
		var m := ShaderMaterial.new()
		m.shader = SHADER_PASS
		m.set_shader_parameter("off", 1.0 if i == 0 else float(PASSES[i - 1]) * k)
		tr.material = m
		vp.add_child(tr)
	return chain

# at start (Motion, a moment after the first screen): one chain made and drawn once, with the dim's own shader on a
# 1 x 1 corner of it, so neither the nodes nor the shaders are made on the first sheet's open frame
static func prewarm(tree: SceneTree) -> void:
	if not enabled() or tree == null or not _idle.is_empty():
		return
	var chain := _borrow(tree)
	if chain.is_empty():
		return
	var outer := chain[chain.size() - 1]
	var dot := ColorRect.new()
	dot.size = Vector2(1, 1)
	var dm := ShaderMaterial.new()
	dm.shader = SHADER_DIM
	dm.set_shader_parameter("ready", 1.0)
	dm.set_shader_parameter("frost_tex", outer.get_texture())
	dot.material = dm
	outer.add_child(dot)
	for vp in chain:
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	tree.create_timer(0.2).timeout.connect(func() -> void:
		if is_instance_valid(dot):
			dot.queue_free()
		_give_back(chain))
