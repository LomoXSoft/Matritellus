extends RefCounted
## Repair only surveyed edges before houses and their pavement slabs are made.
## These are the very same polygons used by the map. No new solid or live node.
const DATA := "res://data/medianeras.json"

static func apply(houses: Array) -> void:
	var fixes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	for h: Dictionary in houses:
		if not fixes.has(h.id):
			continue
		var fix: Dictionary = fixes[h.id]
		if fix.has("split") and h.pieces[0].ring == fix.split.original:
			h.pieces.pop_front()
			h.pieces.append_array(fix.split.parts)
		for piece: Dictionary in h.pieces:
			for edge: Array in piece.edges:
				# Match the two endpoints, not just an index that can move on a new bake.
				var segment := edge.slice(0, 4)
				if fix.get("front") == segment:
					var a := Vector2(edge[2],edge[3])
					var b := Vector2(edge[0],edge[1])
					var u := a.direction_to(b)
					h.o = [edge[2],edge[3]]
					h.u = [u.x,u.y]
					h.len = a.distance_to(b)
				if fix.get("private") == segment or segment in fix.get("sides",[]):
					# Full-height render, no second shopfront or pavement on the inside.
					edge[4] = 0
					edge[5] = 0
