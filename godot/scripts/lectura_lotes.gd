extends RefCounted
## Each worker owns a cursor and one cell. The scene thread consumes records
## in the original order, and retains the synchronous path for any miss.
const AHEAD := 2
const LIMIT := 8 * 1024 * 1024

class Batch:
	var cell: String
	var offsets: Array
	var job := -1
	var records := {}
	var bytes := 0

var _path: String
var _end: int
var _queue: Array[Batch] = []
var _jobs := {}
var _next := 0
var waits_us := 0
var hits := 0
var misses := 0
var peak_batch := 0

func begin(path: String, end: int, cells: Dictionary, details: Dictionary) -> void:
	_path = path
	_end = end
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

func _fill() -> void:
	while _next < _queue.size() and _jobs.size() < AHEAD:
		var b := _queue[_next]
		_next += 1
		if b.offsets.is_empty():
			continue
		_jobs[b.cell] = b
		b.job = WorkerThreadPool.add_task(_decode.bind(b))

func _decode(b: Batch) -> void:
	var file := FileAccess.open(_path, FileAccess.READ)
	if file == null:
		return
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
	file.close()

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
	_jobs.clear()
	_queue.clear()
	_next = 0
