extends "res://scripts/obra.gd"
## --interiores-cerca is opt-in. Single-commit indoor sets only. Run the entire
## layout exactly once, including RNG, solids, seats, lights and collectibles.
## Keep every surface needed by the ground check in place. Record the rest
## in its original order before expanding it into triangles.
const NEAR_DOOR := 30.0
const INSIDE_RADIUS := 55.0
const BUDGET_US := 1800
static var _interiors := preload("res://scripts/precarga_pc.gd").enabled or (OS.get_cmdline_user_args().has("--interiores-cerca") and not OS.get_cmdline_user_args().has("--preparar"))
static var _frame := -1
static var _spent_us := 0

var _recording := _interiors and not no_write
var _fixed: Array = []
var _late: Array = []
var _ops := PackedFloat64Array()
var _frames: Array[Transform3D] = []
var _starts := PackedInt32Array()
var _faces: Array = []
var _order := {}                # original key order -> plain mesh or finish group
var _groups := {}               # finish group -> mesh
var _first := 0                  # where meshes belong among labels, lamps, etc.
var _pending: Array = []
var _colours: Dictionary = {}
var _cursor := 0
var _frame_index := 0
var _total_us := 0
var _peak_us := 0
var _slices := 0

## Keep entire colour groups that contribute to MapData's floor cells. A
## site may also postpone named decorative surfaces such as posters or signs.
func _interior_materials(fixed: Array, late: Array = []) -> void:
	_fixed = fixed
	_late = late

func _deferred(key) -> bool:
	return not _fixed.has(key) if key is int else _late.has(key)

## Eight doubles per command, plus a ninth for drums and balls. Keep the
## double-precision arguments (x+w before Vector3 conversion) and each change
## of frame. Positive keys are RGB. Negative keys index the named materials.
enum { BLOCK, DRUM, BALL, FACE }
func _tool(key) -> SurfaceTool:
	if _recording and not _order.has(key):
		_order[key] = null
	return super(key)

func _record(op: int, key, a: float, b: float, c: float, d: float, e: float, f: float) -> void:
	if not _order.has(key):
		_order[key] = null
	if _frames.is_empty() or _frames.back() != _xf:
		_starts.append(_ops.size())
		_frames.append(_xf)
	_ops.append(op)
	_ops.append(key if key is int else -1 - _late.find(key))
	_ops.append(a)
	_ops.append(b)
	_ops.append(c)
	_ops.append(d)
	_ops.append(e)
	_ops.append(f)

func box(x: float, y: float, z: float, w: float, h: float, d: float, key) -> void:
	if _recording and _deferred(key):
		if w > 0 and h > 0 and d > 0:
			_record(BLOCK, key, x, y, z, w, h, d)
			pieces += 1
		return
	super(x, y, z, w, h, d, key)

func drum(foot: Vector3, r0: float, r1: float, h: float, key, sides := 14) -> void:
	if _recording and _deferred(key):
		_record(DRUM, key, foot.x, foot.y, foot.z, r0, r1, h)
		_ops.append(sides)
		pieces += 1
		return
	super(foot, r0, r1, h, key, sides)

func ball(mid: Vector3, r: float, key, squash := 1.0, sides := 12, rings := 7) -> void:
	if _recording and _deferred(key):
		_record(BALL, key, mid.x, mid.y, mid.z, r, squash, sides)
		_ops.append(rings)
		pieces += 1
		return
	super(mid, r, key, squash, sides, rings)

func tri(a: Vector3, b: Vector3, c: Vector3, key, n: Vector3, uvs = null) -> void:
	if _recording and _deferred(key):
		_record(FACE, key, _faces.size(), 0, 0, 0, 0, 0)
		_faces.append([a, b, c, null, n, uvs])
		return
	super(a, b, c, key, n, uvs)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, key, n: Vector3, uvs = null) -> void:
	if _recording and _deferred(key):
		_record(FACE, key, _faces.size(), 0, 0, 0, 0, 0)
		_faces.append([a, b, c, d, n, uvs])
		return
	super(a, b, c, d, key, n, uvs)

## Each set retains its own _process (the church, for instance). A temporary
## child runs after the players and cameras, even when this particular set is
## hidden. It owns no world reference and goes away with the town on travel.
class Watch extends Node:
	func _process(_dt: float) -> void:
		if get_parent()._watch_interior():
			set_process(false)
			queue_free()

func _commit() -> void:
	_recording = false
	if _ops.is_empty():
		_order.clear()
		super()
		return
	_first = get_child_count()
	_publish_interior(0, 0, true)
	var watch := Watch.new()
	watch.process_priority = 50
	add_child(watch)

func _watch_interior() -> bool:
	if _ops.is_empty():
		return true
	var game = W.get_parent()
	if game == null:
		return false
	var back_door = get("back")
	var here = game.get("inside_of")
	var urgent: bool = here == self or (back_door != null and here == back_door)
	var near := _cursor > 0
	var origin := Vector2(position.x, position.z)
	var front: Vector2 = get("door_out")
	var other: Vector2 = back_door.door_out if back_door != null else front
	var player = game.get("player")
	if player != null:
		var p: Vector2 = player.p
		urgent = urgent or p.distance_squared_to(origin) < INSIDE_RADIUS * INSIDE_RADIUS
		near = near or (game.get("in_car") == null and minf(front.distance_squared_to(p), other.distance_squared_to(p)) < NEAR_DOOR * NEAR_DOOR)
	var others = game.get("others")
	if others is Array:
		for p: Vector2 in others:
			urgent = urgent or p.distance_squared_to(origin) < INSIDE_RADIUS * INSIDE_RADIUS
			near = near or minf(front.distance_squared_to(p), other.distance_squared_to(p)) < NEAR_DOOR * NEAR_DOOR
	var cam := get_viewport().get_camera_3d()
	urgent = urgent or (cam != null and _view_inside(cam, origin))
	var cameras = game.get("other_cams")
	if cameras is Array:
		for c in cameras:
			if is_instance_valid(c) and c.is_inside_tree() and _view_inside(c, origin):
				urgent = true
				break
	if urgent:
		# A teleport, the rear entrance or an interior camera has no lead time.
		_draw_interior(0)
	elif near and (_cursor > 0 or ((get("open") or get("misa")) and game.get("phase") in ["play", "free"])):
		# One soft budget for the entire street. Once started, finish a set
		# even if the player leaves, so it never retains half-built tools.
		var now := Engine.get_process_frames()
		if _frame != now:
			_frame = now
			_spent_us = 0
		if _spent_us < BUDGET_US:
			_spent_us += _draw_interior(BUDGET_US - _spent_us)
	return _ops.is_empty()

func _view_inside(cam: Camera3D, origin: Vector2) -> bool:
	var p := cam.global_position
	return Vector2(p.x, p.z).distance_squared_to(origin) < INSIDE_RADIUS * INSIDE_RADIUS

func _draw_interior(budget_us: int) -> int:
	if _ops.is_empty():
		return 0
	var start := Time.get_ticks_usec()
	var before := pieces
	var frame := _xf
	while _cursor < _ops.size():
		var j := _cursor
		if _frame_index + 1 < _starts.size() and j >= _starts[_frame_index + 1]:
			_frame_index += 1
		_xf = _frames[_frame_index]
		var key = int(_ops[j + 1])
		if key < 0:
			key = _late[-key - 1]
		_cursor += 8
		match int(_ops[j]):
			BLOCK:
				box(_ops[j + 2], _ops[j + 3], _ops[j + 4], _ops[j + 5], _ops[j + 6], _ops[j + 7], key)
			DRUM:
				drum(Vector3(_ops[j + 2], _ops[j + 3], _ops[j + 4]), _ops[j + 5], _ops[j + 6], _ops[j + 7], key, int(_ops[j + 8]))
				_cursor += 1
			BALL:
				ball(Vector3(_ops[j + 2], _ops[j + 3], _ops[j + 4]), _ops[j + 5], key, _ops[j + 6], int(_ops[j + 7]), int(_ops[j + 8]))
				_cursor += 1
			FACE:
				var f: Array = _faces[int(_ops[j + 2])]
				if f[3] == null:
					tri(f[0], f[1], f[2], key, f[4], f[5])
				else:
					quad(f[0], f[1], f[2], f[3], key, f[4], f[5])
		if budget_us > 0 and Time.get_ticks_usec() - start >= budget_us:
			break
	_xf = frame
	pieces = before
	if _cursor == _ops.size() and _publish_interior(start, budget_us):
		_restore_order()
		_ops.clear()
		_starts.clear()
		_frames.clear()
		_faces.clear()
		_fixed = []
		_late = []
	var us := Time.get_ticks_usec() - start
	_slices += 1
	_total_us += us
	_peak_us = maxi(_peak_us, us)
	if _ops.is_empty() and OS.get_cmdline_user_args().has("--timing"):
		print("interior: %s %d slices, %d us total, %d us peak, %d us at door" % [
			get_script().resource_path.get_file(), _slices, _total_us, _peak_us, us if budget_us == 0 else 0])
	return us

## Commit independent materials one at a time (loading the pictures in separate
## frames if necessary). Keep the plain colours together so Obra still produces
## exactly the original merged meshes, in order, with the original draw ranges.
func _publish_interior(start: int, budget_us: int, initial := false) -> bool:
	if _pending.is_empty() and not _tools.is_empty():
		_pending = _tools.keys()
		_pending.reverse()
	while not _pending.is_empty():
		if budget_us > 0 and Time.get_ticks_usec() - start >= budget_us:
			return false
		var key = _pending.pop_back()
		var group := _commit_key(self, key, _tools[key], _colours)
		_tools.erase(key)
		if group == "":
			_order[key] = get_child(-1)
			if not initial:
				_show_piece(get_child(-1))
		else:
			_order[key] = group
	while not _colours.is_empty():
		if budget_us > 0 and Time.get_ticks_usec() - start >= budget_us:
			return false
		var gk: String = _colours.keys()[0]
		_commit_group(self, gk, _colours[gk])
		_colours.erase(gk)
		_groups[gk] = get_child(-1)
		if not initial:
			_show_piece(get_child(-1))
	return true

func _show_piece(c: Node) -> void:
	call("_indoors", c)
	if not OS.get_cmdline_user_args().has("--todo"):
		Parts.thin(c)

## Obra appends standalone meshes first, then merged groups in the order
## each group first occurred. Keep that order even for transparent surfaces.
func _restore_order() -> void:
	var i := _first
	var after := {}
	for item in _order.values():
		if item is String:
			after[item] = _groups[item]
		else:
			move_child(item, i)
			i += 1
	for mi in after.values():
		move_child(mi, i)
		i += 1
	_order.clear()
	_groups.clear()
