extends RefCounted
## Repair only surveyed edges before houses and their pavement slabs are made.
## These are the very same polygons used by the map. No new solid or live node.
const DATA := "res://data/medianeras.json"

# Sevilla / Cristo. The cadastral cut left five metres of paving between
# the white boundary and the house. Share the survey with the patio and balcony.
const CR_JOIN := Vector2(306.85,393.05)
const CR_SIDE := Vector2(308.19,386.94)
const CR_FRONT := Vector2(307.04,385.95)
const CR_NEIGHBOR := Vector2(294.84,378.57)
const CR_BASE := -11.32

# The beige house joins the white terrace flush on Lepanto. Its opposite
# corner stays on the existing line of Calle de Don Juan de Austria.
const LE_JOIN := Vector2(625.55,317.44)
const LE_FRONT := Vector2(627.47,308.81)

const SOCORRO_JOIN := Vector2(-77.80,-573.22)
const CONSUEGRA_JOIN := Vector2(-395.64,-590.59)
const MONJAS_JOIN := Vector2(-542.12,-520.96)

static func align_corners(houses: Array, outlines: Array) -> void:
	for house: Dictionary in houses:
		match house.id:
			"soc_6":
				# The low house on the photograph reaches the right jamb.
				var side := Vector2(-74.72,-582.51)
				_align(house,outlines,[-64.08,-579.01,-68.37,-570.15],{2:SOCORRO_JOIN,3:side},
					[Vector2(-71.63,-581.51),Vector2(-74.70,-572.16)],
					[side,SOCORRO_JOIN],SOCORRO_JOIN,Vector2(-68.37,-570.15),house.base)
			"co_18t":
				# Stop both the low wall and its map collision at the new chamfer.
				var back := Vector2(-395.73,-591.18)
				_align(house,outlines,[-403.14,-589.44,-403.23,-590.03],{2:back,3:CONSUEGRA_JOIN},
					[Vector2(-388.96,-591.59),Vector2(-389.11,-592.25)],
					[CONSUEGRA_JOIN,back],Vector2(-403.14,-589.44),CONSUEGRA_JOIN,house.base)
			"cip_m119":
				_join_monjas(house,outlines)
			"sev_b020":
				_align(house,outlines, [303.16,382.18,302.01,390.93], {0:CR_SIDE,1:CR_JOIN,8:CR_FRONT},
					[Vector2(302.06,390.94),Vector2(303.21,382.19),Vector2(302.54,381.21)],
					[Vector2(291.46,389.81),CR_JOIN,CR_SIDE,CR_FRONT,CR_NEIGHBOR], CR_FRONT,CR_NEIGHBOR,CR_BASE)
			"dja_l13":
				_align(house,outlines, [622.47,317.04,624.38,308.4], {0:LE_JOIN,1:LE_FRONT},
					[Vector2(624.35,308.37),Vector2(622.44,317.07)],
					[LE_FRONT,LE_JOIN],Vector2(639.37,310.38),LE_FRONT,house.base)

# The stone wing of Monjas 119 belongs to the two-storey porch house.
# End the old low roof against it and keep the rest of the garden front.
static func _join_monjas(house: Dictionary,outlines: Array) -> void:
	var piece: Dictionary = house.pieces[0]
	if piece.ring.slice(4,10)!=[-544.81,-521.3,-536.18,-520.22,-535.22,-519.26]:
		return
	for ring: PackedVector2Array in outlines:
		var i := ring.find(Vector2(-536.16,-520.26))
		if i<1 or i+1>=ring.size() or ring[i-1]!=Vector2(-535.17,-519.26) or ring[i+1]!=Vector2(-544.86,-521.32):
			continue
		ring[i] = MONJAS_JOIN
		var other := Vector2(-566.19,-523.96)
		var u := MONJAS_JOIN.direction_to(other)
		house.o = [MONJAS_JOIN.x,MONJAS_JOIN.y]
		house.u = [u.x,u.y]
		house.len = MONJAS_JOIN.distance_to(other)
		piece.ring = piece.ring.slice(0,6)+house.o
		piece.edges.resize(3)
		piece.edges[2][2] = MONJAS_JOIN.x
		piece.edges[2][3] = MONJAS_JOIN.y
		piece.edges.append(house.o+[piece.ring[0],piece.ring[1],0,0])
		return

# The collision bake merges collinear edges. Match both source shapes before
# changing either and restore the fixed points at the neighbouring plots.
static func _align(house: Dictionary, outlines: Array, original: Array, moved: Dictionary,
		old_wall: Array, wall: Array, start: Vector2, end: Vector2, base: float) -> void:
	var piece: Dictionary = house.pieces[0]
	if piece.ring.slice(0,4) != original or piece.edges.size()*2 != piece.ring.size():
		return
	for ring: PackedVector2Array in outlines:
		var i := ring.find(old_wall[0])
		if i<0 or ring.slice(i,i+old_wall.size()) != PackedVector2Array(old_wall):
			continue
		for j in old_wall.size():
			ring.remove_at(i)
		for j in wall.size():
			ring.insert(i+j,wall[j])
		var axis := start.direction_to(end)
		house.o = [start.x,start.y]
		house.u = [axis.x,axis.y]
		house.len = start.distance_to(end)
		house.base = base
		for index: int in moved:
			var pt: Vector2 = moved[index]
			piece.ring[index*2] = pt.x
			piece.ring[index*2+1] = pt.y
			piece.edges[index][0] = pt.x
			piece.edges[index][1] = pt.y
			piece.edges[index-1][2] = pt.x
			piece.edges[index-1][3] = pt.y
		return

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
