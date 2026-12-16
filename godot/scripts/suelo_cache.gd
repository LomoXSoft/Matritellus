extends RefCounted
## Visual floor coverage of the hand-built town. The exporter sees the same relief
## but not necessarily the same decoration, renderer or floating-point results.
## Only reuse a surface with the exact same world-space triangles.
const FILE := "res://envio/suelo.cache"
const OUTPUT := "user://suelo_envio.cache"
const VERSION := "MATRITELLUS-SUELO-1"
const MIN_VERTICES := 90
const MAX_BYTES := 12000000

var baking := false
var records := {}
var hits := 0
var misses := 0
var empty := 0
var read_ms := 0
var scanned := 0
var avoided := 0

# Preserve the exact byte stream of signature(), including the vertex count.
# The largest surfaces can take longer to hash than the frame's whole budget.
# Only the active surface keeps a cursor. Its positions stay private to FaceScan
# until the signature matches and the entire mesh has finished.
const VERTEX_BATCH := 4096       # 48 KiB of Vector3 on single precision builds
const INDEX_BATCH := 12288
const CELL_BATCH := 1024
enum Result { PENDING, HIT, MISS }
class Lookup:
	var sha: HashingContext
	var vertex := 0
	var index := 0
	var token := ""
	var pairs := PackedInt32Array()
	var offset := 0

var profile := false
var sign_us := 0
var restore_us := 0
var sign_max := 0
var restore_max := 0

static func digest(data: PackedByteArray) -> PackedByteArray:
	var sha := HashingContext.new()
	sha.start(HashingContext.HASH_SHA256)
	sha.update(data)
	return sha.finish()

static func signature(vertices: PackedVector3Array, indices: PackedInt32Array) -> String:
	# The length boundary distinguishes vertex bytes from indices, including an
	# indexed mesh that happens to have the same total byte length as a flat one.
	var sha := HashingContext.new()
	sha.start(HashingContext.HASH_SHA256)
	sha.update(var_to_bytes(vertices.size()))
	sha.update(vertices.to_byte_array())
	if not indices.is_empty():
		sha.update(indices.to_byte_array())
	return sha.finish().hex_encode()

static func _sign_step(q: Lookup, vertices: PackedVector3Array, indices: PackedInt32Array, deadline: int) -> void:
	if q.sha == null:
		if not deadline or vertices.size() * 3 + indices.size() <= INDEX_BATCH:
			q.token = signature(vertices, indices)
			return
		q.sha = HashingContext.new()
		q.sha.start(HashingContext.HASH_SHA256)
		q.sha.update(var_to_bytes(vertices.size()))
	while q.vertex < vertices.size():
		var end := mini(vertices.size(), q.vertex + VERTEX_BATCH)
		q.sha.update(vertices.slice(q.vertex, end).to_byte_array())
		q.vertex = end
		if deadline and Time.get_ticks_usec() >= deadline:
			return
	while q.index < indices.size():
		var end := mini(indices.size(), q.index + INDEX_BATCH)
		q.sha.update(indices.slice(q.index, end).to_byte_array())
		q.index = end
		if deadline and Time.get_ticks_usec() >= deadline:
			return
	q.token = q.sha.finish().hex_encode()
	q.sha = null

func lookup_step(q: Lookup, vertices: PackedVector3Array, indices: PackedInt32Array, cells: Dictionary, tris: int, deadline: int) -> Result:
	if q.token.is_empty():
		var start := Time.get_ticks_usec() if profile else 0
		_sign_step(q, vertices, indices, deadline)
		if profile:
			var took := Time.get_ticks_usec() - start
			sign_us += took
			sign_max = maxi(sign_max, took)
		if q.token.is_empty():
			return Result.PENDING
		if not records.has(q.token):
			misses += 1
			return Result.MISS
		q.pairs = records[q.token]
		if deadline and Time.get_ticks_usec() >= deadline:
			return Result.PENDING
	return _restore_step(q, cells, tris, deadline)

func _restore_step(q: Lookup, cells: Dictionary, tris: int, deadline: int) -> Result:
	var start := Time.get_ticks_usec() if profile else 0
	var a := q.pairs
	while q.offset < a.size():
		var end := mini(q.offset + CELL_BATCH * 2, a.size())
		for i in range(q.offset, end, 2):
			cells[Vector2i(a[i], a[i + 1])] = true
		q.offset = end
		if deadline and Time.get_ticks_usec() >= deadline:
			break
	if profile:
		var took := Time.get_ticks_usec() - start
		restore_us += took
		restore_max = maxi(restore_max, took)
	if q.offset < a.size():
		return Result.PENDING
	hits += 1
	avoided += tris
	if a.is_empty():
		empty += 1
	return Result.HIT

func read_file(path: String, key: Array) -> bool:
	records.clear()
	var t0 := Time.get_ticks_msec()
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null or f.get_length() <= 32 or f.get_length() > MAX_BYTES:
		return false
	var checksum := f.get_buffer(32)
	var body := f.get_buffer(f.get_length() - 32)
	if digest(body) != checksum:
		return false
	var doc = bytes_to_var(body)
	if not (doc is Array) or doc.size() != 3 or doc[0] != VERSION or doc[1] != key or not (doc[2] is Dictionary):
		return false
	for k in doc[2]:
		if not (k is String) or not (doc[2][k] is PackedInt32Array) or doc[2][k].size() % 2 != 0:
			return false
	records = doc[2]
	read_ms = Time.get_ticks_msec() - t0
	return not records.is_empty()

func write_file(path: String, key: Array) -> bool:
	if not baking or records.is_empty():
		return false
	var body := var_to_bytes([VERSION, key, records])
	if body.is_empty() or body.size() + 32 > MAX_BYTES:
		return false
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(digest(body))
	f.store_buffer(body)
	f.flush()
	var ok := f.get_error() == OK and f.get_length() == body.size() + 32
	f.close()
	return ok

func keep(token: String, cells: Dictionary) -> void:
	var a := PackedInt32Array()
	a.resize(cells.size() * 2)
	var i := 0
	for k: Vector2i in cells:
		a[i] = k.x
		a[i + 1] = k.y
		i += 2
	records[token] = a

func restore(token: String, cells: Dictionary, tris: int) -> bool:
	if not records.has(token):
		misses += 1
		return false
	var q := Lookup.new()
	q.pairs = records[token]
	return _restore_step(q, cells, tris, 0) == Result.HIT

func report() -> void:
	print("floor cache: %d surfaces, %d hits (%d empty), %d misses, %d triangles skipped, %d scanned, read in %d ms" % [
		records.size(), hits, empty, misses, avoided, scanned, read_ms])
	if profile:
		print("floor lookup: SHA256 %.2f ms (peak %.2f), restore %.2f ms (peak %.2f)" % [
			sign_us * 0.001, sign_max * 0.001, restore_us * 0.001, restore_max * 0.001])
