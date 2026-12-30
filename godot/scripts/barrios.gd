extends RefCounted
## --barrios. Only the render meshes of walls and plain colours in the small
## house cells. Gameplay, signs, dynamic cloth, slabs and collisions stay put.
## A complete cache without this optional directory still works normally.
const Parts = preload("res://scripts/parts.gd")
const STEP := 6.0
const EDGE := 14.0
const AHEAD := 100.0
const KEEP := 170.0
# A soft limit on the raw bytes of *all* loaded blocks, not extra memory.
# A currently visible view (including two cameras) always takes priority.
const REUSE_BYTES := 136 * 1024 * 1024
const MAX_WORKERS := 2
const MAX_RECORD := 128 * 1024 * 1024

class Block:
	var caster := false
	var rect := Rect2()
	var bounds := AABB()
	var bounded := true
	var records: Array = []
	var nodes: Array[MeshInstance3D] = []
	var task := -1
	var loaded := false
	var pending := false
	var gap := INF
	var priority := INF
	var predicted := false
	var bytes := 0
	var touched := 0
	var retry := 0
	var surfaces: Array = []  # worker output, only touched after the task finishes

var index := {}
var blocks := {}
var total_bytes := 0
var live_bytes := 0
var resident := 0
var misses := 0
var peak_bytes := 0
var peak_usec := 0
var peak_at := Vector3.ZERO
var last_us := 0
var waits := 0
var prediction := Vector3.ZERO
var _planned := Vector3.ZERO
var destination := Vector3.INF
var _aim := Vector3.INF
var _next_planes: Array = []
var _visual := OS.get_cmdline_user_args().has("--sectores-visuales")
var stream_walls := _visual and OS.get_cmdline_user_args().has("--fachadas-cerca")
var _shadows := false
var _sectors := OS.get_cmdline_user_args().has("--sectores") or _visual
var _ahead := 55.0 if _sectors else AHEAD
var _keep := 120.0 if _sectors else KEEP
var _motion := preload("res://scripts/prevision_sectores.gd").new()
var _predict := _sectors and not OS.get_cmdline_user_args().has("--sin-prediccion")
var _prefetched := 0
var _dropped := 0
var _source: FileAccess
var _lock := Mutex.new()
var _views: Array = []
var _planes: Array = []
var _radius_bound := 0.0
var _warming := false
var _turn := 0
var reuse_bytes := 0 if OS.get_cmdline_user_args().has("--barrios-sin-reserva") else (108 * 1024 * 1024 if _sectors else REUSE_BYTES)
var _queue: Array[Block] = []
var _tasks: Array[Block] = []
var _closed := false
var _waiting_retry := false
var _diagnose := OS.get_cmdline_user_args().has("--timing")

static func eligible(cell: String, key) -> bool:
	return cell.begins_with("s:") and key is String and (key == "col" or (key.begins_with("r@") and key.substr(2).is_valid_int()))

static func describe(cell: String, mi: MeshInstance3D, key, turn: float, tris: int, z: PackedByteArray, raw_size: int) -> Dictionary:
	var box := mi.transform * mi.mesh.get_aabb()
	return {"cell": cell, "kind": key, "turn": turn, "tris": tris, "zs": z.size(),
		"rs": raw_size, "hash": hash(z), "rect": Rect2(box.position.x, box.position.z, box.size.x, box.size.z),
		"bounds": box}

# Verify the entire directory against the main index before skipping any work.
# A second handle keeps the cursor independent of the fine-detail stream.
func open_cache(f: FileAccess, idx: Dictionary, seen: Dictionary, end: int, seed_path := "") -> bool:
	var entries = idx.get("walls")
	if not (entries is Dictionary) or entries.is_empty() or hash(var_to_bytes(entries)) != idx.get("walls_hash"):
		return false
	var src := FileAccess.open(f.get_path_absolute() if seed_path == "" else seed_path, FileAccess.READ)
	if src == null or src.get_length() != f.get_length():
		return false
	for at in entries:
		var e = entries[at]
		if not (e is Dictionary and e.has_all(["cell", "kind", "turn", "tris", "rect", "zs", "rs", "hash"])):
			return false
		if not (at is int and e["cell"] is String and seen.get(at) == e["cell"] and eligible(e["cell"], e["kind"])):
			return false
		if idx["fine"].get(e["cell"], {}).get("at") == at:
			return false
		if not (e["rect"] is Rect2 and e["rect"].is_finite() and e["rect"].size.x >= 0.0 and e["rect"].size.y >= 0.0):
			return false
		if e.has("bounds"):
			if not e["bounds"] is AABB or not e["bounds"].is_finite() or e["bounds"].size.y < 0:
				return false
			var box: AABB = e["bounds"]
			if e["rect"] != Rect2(box.position.x, box.position.z, box.size.x, box.size.z):
				return false
		if not (e["tris"] is int and e["tris"] > 0 and e["turn"] is float and is_finite(e["turn"])):
			return false
		src.seek(at)
		var zs := src.get_32()
		var rs := src.get_32()
		if zs != e["zs"] or rs != e["rs"] or rs <= 0 or rs > MAX_RECORD or zs <= 0 or src.get_position() + zs > end:
			return false
		var z := src.get_buffer(zs)
		if z.size() != zs or hash(z) != e["hash"]:
			return false
	_source = src
	index = entries
	return true

func attach(at: int, mi: MeshInstance3D) -> void:
	var record: Dictionary = index[at]
	var name: String = record["cell"]
	# Separate shadow casters from the smaller, non-shadowing trim. A change
	# of quality can restore the former without loading all the latter.
	var caster: bool = stream_walls and record["kind"] != "col"
	if caster:
		name += ":walls"
	if not blocks.has(name):
		blocks[name] = Block.new()
	var b: Block = blocks[name]
	b.caster = caster
	if record.has("bounds"):
		b.bounds = record["bounds"] if b.nodes.is_empty() else b.bounds.merge(record["bounds"])
		_radius_bound = maxf(_radius_bound, b.bounds.get_center().length() + b.bounds.size.length() * 0.5)
	else:
		b.bounded = false
	b.rect = record["rect"] if b.nodes.is_empty() else b.rect.merge(record["rect"])
	b.nodes.append(mi)
	b.records.append(at)
	b.bytes += record["rs"]
	total_bytes += record["rs"]

# Worker: only the cursor is shared. Never access nodes or the rendering server.
func _decode(b: Block) -> void:
	var out: Array = []
	for at: int in b.records:
		var e: Dictionary = index[at]
		_lock.lock()
		_source.seek(at + 8)
		var z := _source.get_buffer(e["zs"])
		_lock.unlock()
		if z.size() != e["zs"] or hash(z) != e["hash"]:
			return
		var raw := z.decompress(e["rs"], FileAccess.COMPRESSION_ZSTD)
		var record = bytes_to_var(raw) if raw.size() == e["rs"] else null
		if not (record is Dictionary and record.get("gk") == e["kind"] and record.get("turn") == e["turn"] and record.get("tris") == e["tris"]):
			return
		var parts = record.get("s")
		if not (parts is Array) or parts.is_empty():
			return
		out.append(parts)
	b.surfaces = out

func _join(b: Block) -> void:
	if b.task >= 0:
		WorkerThreadPool.wait_for_task_completion(b.task)
		b.task = -1
		_tasks.erase(b)

func _put(b: Block) -> void:
	b.pending = false
	if b.surfaces.size() != b.nodes.size():
		misses += 1
		_waiting_retry = true
		b.retry = Time.get_ticks_msec() + 1000
		push_warning("House block unavailable, will retry: %s" % b.rect)
		return
	for i in b.nodes.size():
		var am := ArrayMesh.new()
		am.set("_surfaces", b.surfaces[i])
		var mi := b.nodes[i]
		mi.mesh = am
		Parts.thin(mi)
	b.surfaces = []
	b.loaded = true
	if b.predicted:
		_prefetched += 1
	b.retry = 0
	live_bytes += b.bytes
	peak_bytes = maxi(peak_bytes, live_bytes)
	resident += 1

func _drop(b: Block) -> void:
	_dropped += 1
	for mi in b.nodes:
		mi.mesh = null
	b.loaded = false
	resident -= 1
	live_bytes -= b.bytes

# Circle enclosing the far plane, rather than a far-metre circle which would
# miss the corners of a wide view. All heights and all yaw angles are covered.
static func camera_view(camera: Camera3D) -> Vector3:
	var t := camera.get_camera_transform()
	var size := camera.get_viewport().get_visible_rect().size
	var radius := camera.far
	for corner: Vector2 in [Vector2.ZERO, Vector2(size.x, 0), Vector2(0, size.y), size]:
		radius = maxf(radius, t.origin.distance_to(camera.project_position(corner, camera.far)))
	return Vector3(t.origin.x, radius, t.origin.z)

# While the loading board hides the world, spread uploads over several
# frames. The first active view is always synchronised, even after a cut.
func prime(p: Vector2) -> void:
	_warming = true
	# Stage a mobile far plane while the loading board still covers the scene.
	var radius := 485.0 if _sectors and not Settings.lean() else 270.0
	# The loading board covers all 3D. A smaller speculative circle still
	# gets the full mandatory frustum synchronously before 3D is enabled.
	if _visual and Settings.compact_memory:
		radius = 105.0
		_keep = 65.0
		reuse_bytes = 0
	update([Vector3(p.x, radius, p.y)])

## The next shot is a hint, never a second mandatory view. A cancelled
## sequence discards the hint without joining background tasks prematurely.
func anticipate(eye := Vector3.INF, target := Vector3.INF) -> void:
	if not _predict or (destination == eye and _aim == target):
		return
	destination = eye
	_aim = target
	_next_planes.clear()
	_views.clear()

func follow(cam: Camera3D, others: Array) -> void:
	if _closed or cam == null:
		return
	if _warming:
		_warming = false
		_views.clear()
	var views := [camera_view(cam)]
	var planes := [cam.get_frustum()] if _visual else []
	# Transform a copy of the active lens to the announced pose. Never turn
	# the live camera or treat a hint as an additional mandatory view.
	if _visual and destination.is_finite() and _aim.is_finite() and _next_planes.is_empty():
		var ray := _aim - destination
		if ray.cross(Vector3.UP).length_squared() > 0.000001:
			var pose := Transform3D(Basis.looking_at(ray), destination)
			var change := pose * cam.get_camera_transform().affine_inverse()
			for plane: Plane in planes[0]:
				_next_planes.append(change * plane)
	for other in others:
		if other != cam and is_instance_valid(other) and other.is_inside_tree():
			views.append(camera_view(other))
			if _visual:
				planes.append(other.get_frustum())
	if _predict:
		if views.size() == 1:
			prediction = _motion.sample(views[0], Time.get_ticks_usec())
		else:
			prediction = Vector3.ZERO
			_motion.reset()
	update(views, false, planes)

## Each outward
## plane gives a lower bound on the gap to the camera's visible volume.
## Straddling a boundary always keeps the entire block. Old indices have
## no 3D bounds and use the enclosing disc for every camera as before.
static func _gap(b: Block, eye: Vector3, planes: Array, offset := Vector3.ZERO) -> float:
	var gap := distance(b.rect, eye + offset)
	if not b.bounded or planes.size() != 6:
		return gap
	var center := b.bounds.get_center() - offset
	var half := b.bounds.size * 0.5
	for plane: Plane in planes:
		gap = maxf(gap, plane.distance_to(center) - plane.normal.abs().dot(half))
	return gap

func _turned(planes: Array) -> bool:
	if planes.size() != _planes.size():
		return true
	for i in planes.size():
		if planes[i].size() != _planes[i].size():
			return true
		for j in planes[i].size():
			var before: Plane = _planes[i][j]
			var after: Plane = planes[i][j]
			# Bound the change in signed distance at every vertex, including
			# a stationary camera changing zoom, pitch or split-screen aspect.
			if absf(after.d - before.d) + (after.normal - before.normal).length() * _radius_bound >= STEP:
				return true
	return false

static func distance(rect: Rect2, view: Vector3) -> float:
	var p := Vector2(view.x, view.z)
	var nearest := p.clamp(rect.position, rect.end)
	return p.distance_to(nearest) - view.y

func _changed(views: Array) -> bool:
	if views.size() != _views.size():
		return true
	for i in views.size():
		var old: Vector3 = _views[i]
		var cur: Vector3 = views[i]
		if absf(cur.y - old.y) > 1.0 or cur.distance_squared_to(old) >= STEP * STEP:
			return true
	return false

func update(views: Array, force := false, planes: Array = []) -> void:
	if _closed or views.is_empty():
		return
	var begin_us := Time.get_ticks_usec() if _diagnose else 0
	var now := Time.get_ticks_msec()
	# An off-camera wall can cast into the view even at sunrise. Use the
	# requested quality, including while Siesta temporarily holds shadows.
	var shadows: bool = stream_walls and int(Settings.data.get("shadows", 0)) > 0
	if force or shadows != _shadows or _changed(views) or _turned(planes) or prediction.distance_squared_to(_planned) >= 16.0 * 16.0:
		_shadows = shadows
		_views = views.duplicate()
		_planes = planes
		_planned = prediction
		_queue.clear()
		var spare: Array[Block] = []
		var projected := live_bytes
		var shot := Vector3(destination.x, views[0].y, destination.z)
		var preparing := destination.is_finite() and views.size() == 1
		if preparing and _visual and _next_planes.is_empty():
			shot.y = minf(shot.y, 300.0)
		_turn += 1
		for b: Block in blocks.values():
			b.gap = 0.0 if b.caster and shadows else INF
			for i in views.size():
				var gap := distance(b.rect, views[i]) if planes.is_empty() else _gap(b, views[i], planes[i])
				b.gap = minf(b.gap, gap)
			# Preserve the safety ring. Predictions can never outrank a visible block.
			b.priority = b.gap
			if b.gap >= EDGE and _planned != Vector3.ZERO:
				var ahead := distance(b.rect, views[0] + _planned) if planes.is_empty() else _gap(b, views[0], planes[0], _planned)
				b.priority = minf(b.gap, maxf(EDGE, ahead + 32.0))
			if preparing and b.gap >= EDGE:
				var future := _gap(b, shot, _next_planes)
				b.priority = minf(b.priority, maxf(EDGE, future + _ahead - 20.0))
			b.predicted = b.gap >= _ahead and b.priority < _ahead
			b.pending = false
			if b.priority < _ahead:
				b.touched = _turn
			if b.loaded:
				if b.gap > _keep and not b.predicted:
					spare.append(b)
			elif b.priority < _ahead and now >= b.retry:
				b.pending = true
				_queue.append(b)
				projected += b.bytes
		# Keep recently visited cells for a return trip. Do not retain distant
		# geometry at the expense of the current view or anticipated uploads.
		if projected > reuse_bytes and not spare.is_empty():
			spare.sort_custom(func(a: Block, b: Block):
				return a.touched < b.touched if a.touched != b.touched else a.gap > b.gap)
			for old in spare:
				if projected <= reuse_bytes:
					break
				_drop(old)
				projected -= old.bytes
		_queue.sort_custom(func(a: Block, b: Block): return a.priority < b.priority)
	elif _waiting_retry:
		_waiting_retry = false
		for b: Block in blocks.values():
			if b.retry > 0:
				_waiting_retry = true
				if now >= b.retry:
					b.retry = 0
					_views.clear()
	# A cut may require immediate completion. No arbitrary budget on visible
	# blocks. Normal driving has the width of the prefetch ring to prepare them.
	while not _queue.is_empty() and (force or (not _warming and _queue[0].gap < EDGE)):
		# Overlap the next blocks' reads with the current main-thread upload.
		# At most two decoded blocks can be waiting at any time.
		if _queue.size() > 1:
			_schedule()
		var b: Block = _queue.pop_front()
		waits += 1
		if b.task >= 0:
			_join(b)
		else:
			_decode(b)
		_put(b)
	var put := false
	for b: Block in _tasks.duplicate():
		if not WorkerThreadPool.is_task_completed(b.task):
			continue
		if b.pending and put and not (_warming and _sectors) and not (_visual and destination.is_finite() and views.size() == 1):
			continue
		_join(b)
		if b.pending:
			_queue.erase(b)
			_put(b)
			put = true
		else:
			b.surfaces = []
	_schedule()
	if _diagnose:
		last_us = Time.get_ticks_usec() - begin_us
		if last_us > peak_usec:
			peak_usec = last_us
			peak_at = views[0]

func _schedule() -> void:
	if _tasks.size() < MAX_WORKERS:
		for b: Block in _queue:
			if b.task < 0:
				b.task = WorkerThreadPool.add_task(_decode.bind(b))
				_tasks.append(b)
				if _tasks.size() >= MAX_WORKERS:
					break

func snapshot() -> Dictionary:
	return {"blocks": blocks.size(), "resident": resident, "live_bytes": live_bytes,
		"total_bytes": total_bytes, "peak_bytes": peak_bytes, "waits": waits, "misses": misses,
		"peak_us": peak_usec, "last_us": last_us, "queued": _queue.size(), "workers": _tasks.size(),
		"prefetched": _prefetched, "dropped": _dropped, "cuts": _motion.cuts, "lead_m": prediction.length()}

func report() -> void:
	if _diagnose:
		print("walls: %d meshes, %d/%d blocks, %d/%d bytes resident, %d failures" % [
			index.size(), resident, blocks.size(), live_bytes, total_bytes, misses])
		print("walls: peak %d bytes, %d immediate blocks, worst %.2f ms at %s" % [
			peak_bytes, waits, peak_usec / 1000.0, peak_at])

func close() -> void:
	_closed = true
	for b: Block in _tasks.duplicate():
		_join(b)
		b.surfaces = []
	_queue.clear()
	if _source != null:
		_source.close()
		_source = null

