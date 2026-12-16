extends RefCounted
## Optional --aceras-cache. Each pavement carries only the triangles and cell
## entries added by that mesh, in their original order. MapData sees each
## change at exactly the same point during loading, even on a partial hit.
## This section lives inside the existing, individually compressed record.

static func _signature(record: Dictionary, raw: PackedByteArray) -> int:
	# Bind the derived data to the surface, placement and ground constants.
	return hash([1, record["name"], record["gk"], record["turn"], record["tris"], record["s"],
		MapData.SLAB_CELL, MapData.SLAB_EDGE, MapData.SUNK_RAMP, raw])

static func capture(record: Dictionary, start: int) -> void:
	if start < 0 or MapData.slab_count() != start + record["tris"]:
		return
	var delta := {}
	for key in MapData._slab_cells:
		var list: PackedInt32Array = MapData._slab_cells[key]
		if not list.is_empty() and list[-1] >= start:
			delta[key] = list.slice(list.bsearch(start))
	var raw := var_to_bytes([start, MapData._slab_v.slice(3 * start), MapData._slab_box.slice(4 * start), delta])
	record["slabs"] = raw
	record["slabs_hash"] = _signature(record, raw)

static func restore(record: Dictionary) -> bool:
	var raw = record.get("slabs")
	if not (raw is PackedByteArray) or not record.has("name") or record.get("slabs_hash") != _signature(record, raw):
		return false
	var data = bytes_to_var(raw)
	if not (data is Array) or data.size() != 4 or data[0] != MapData.slab_count():
		return false
	var start := MapData.slab_count()
	var count: int = record["tris"]
	if count <= 0 or not (data[1] is PackedVector2Array and data[2] is PackedFloat32Array and data[3] is Dictionary):
		return false
	if data[1].size() != count * 3 or data[2].size() != count * 4 or data[3].is_empty():
		return false
	# No mutation until the entire delta is known to fit. A miss can then
	# safely run slabs_add, and subsequent records may still hit.
	var cells: Dictionary = data[3]
	for key in cells:
		var indices = cells[key]
		if not (key is Vector2i and indices is PackedInt32Array) or indices.is_empty():
			return false
		for i: int in indices:
			if i < start or i >= start + count:
				return false
	MapData._slab_v.append_array(data[1])
	MapData._slab_box.append_array(data[2])
	for key in cells:
		if MapData._slab_cells.has(key):
			var prev: PackedInt32Array = MapData._slab_cells[key]
			prev.append_array(cells[key])
			MapData._slab_cells[key] = prev
		else:
			MapData._slab_cells[key] = cells[key]
	return true
