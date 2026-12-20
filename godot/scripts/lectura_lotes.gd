extends RefCounted
## Each worker owns a cursor and one cell. The scene thread consumes records
## in the original order, and retains the synchronous path for any miss.
const AHEAD := 2
const LIMIT := 8 * 1024 * 1024

class Batch:
	var cursor: FileAccess
	var cell: String
	var offsets: Array
	var job := -1
	var records := {}
	var bytes := 0

var _free: Array[FileAccess] = []
var _end: int
var _queue: Array[Batch] = []
var _jobs := {}
var _next := 0
var waits_us := 0
var hits := 0
var misses := 0
var peak_batch := 0

func begin(source: FileAccess, end: int, cells: Dictionary, details: Dictionary, seed_path := "") -> void:
	_end = end
	# Another process can publish a replacement while we are driving the
	# load. Pin both readers before starting any jobs, with the same index
	# and header as the scene thread. On mismatch use its original handle.
	var saved := source.get_position()
	for i in AHEAD:
		var cursor := FileAccess.open(source.get_path_absolute() if seed_path == "" else seed_path, FileAccess.READ)
		if cursor == null or cursor.get_length() != source.get_length() or not _matches(source, cursor, 0, mini(end, 4096)) or not _matches(source, cursor, end, source.get_length() - end):
			break
		_free.append(cursor)
	source.seek(saved)
	# Cells were written in the order in which the last house of each was
	# finished. A different order only affects the hit rate.
	for key in cells:
		var b := Batch.new()
		b.cell = key
		b.offsets = cells[key].duplicate()
		if details.has(key):
			b.offsets.erase(details[key]["at"])
		if not b.offsets.is_empty():
			_queue.append(b)
	_fill()

func _matches(source: FileAccess, cursor: FileAccess, start: int, count: int) -> bool:
	source.seek(start)
	cursor.seek(start)
	while count > 0:
		var size := mini(count, 65536)
		var expected := source.get_buffer(size)
		if expected.size() != size or cursor.get_buffer(size) != expected:
			return false
		count -= size
	return count == 0

func _fill() -> void:
	while _next < _queue.size() and not _free.is_empty():
		var b := _queue[_next]
		_next += 1
		if b.offsets.is_empty():
			continue
		b.cursor = _free.pop_back()
		_jobs[b.cell] = b
		b.job = WorkerThreadPool.add_task(_decode.bind(b))

func _decode(b: Batch) -> void:
	var file := b.cursor
	for offset: int in b.offsets:
		if offset < 0 or offset + 8 > _end:
			continue
		file.seek(offset)
		var zs := file.get_32()
		var rs := file.get_32()
		if zs <= 0 or zs > LIMIT or rs <= 0 or rs > LIMIT - b.bytes or offset + 8 + zs > _end:
			continue
		var compressed := file.get_buffer(zs)
		if compressed.size() != zs:
			continue
		var raw := compressed.decompress(rs, FileAccess.COMPRESSION_ZSTD)
		if raw.size() != rs:
			continue
		var mesh = bytes_to_var(raw)
		if mesh is Dictionary and mesh.has_all(["s", "gk", "turn", "tris"]):
			b.records[offset] = mesh
			b.bytes += rs

func take(cell: String) -> Dictionary:
	if not _jobs.has(cell):
		# Do not leave an already consumed cell in the queue.
		for i in range(_next, _queue.size()):
			if _queue[i].cell == cell:
				misses += _queue[i].offsets.size()
				_queue[i].offsets.clear()
				break
		return {}
	var b: Batch = _jobs[cell]
	var start := Time.get_ticks_usec()
	WorkerThreadPool.wait_for_task_completion(b.job)
	waits_us += Time.get_ticks_usec() - start
	_free.append(b.cursor)
	b.cursor = null
	_jobs.erase(cell)
	var ready := b.records
	b.records = {}
	peak_batch = maxi(peak_batch, b.bytes)
	hits += ready.size()
	misses += b.offsets.size() - ready.size()
	_fill()
	return ready

func close() -> void:
	for b: Batch in _jobs.values():
		WorkerThreadPool.wait_for_task_completion(b.job)
		b.cursor.close()
	for cursor in _free:
		cursor.close()
	_free.clear()
	_jobs.clear()
	_queue.clear()
	_next = 0
