extends "res://scripts/obra.gd"
## What the places of a whole plot built by hand on the Carretera Antigua share (the Tanatorio, tanatorio.gd, and the
## co-op's petrol station, labradores.gd; Pretil, 7 Dec 2026): a frame of each piece's own, laid ground that follows the
## relief (cut on its own cells, as Pedroprix's forecourt), the streets' asphalt cut out of it, the random furniture kept
## off it, a wall with its holes, a roof band round a plot of any (convex) shape, a mesh fence on its low wall.
## pedroprix.gd keeps its own copy of these, as approved.

var feet: Array = []                # where things stand on the map (self-test: off the asphalt)
var paved := 0.0                    # square metres laid
var fits := false
var what := ""

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"hormigon":         # concrete, pale and worn
			m = W._tmat(0xc3c0b8, "asphalt", 3.2)
		"asfalto":          # a service lane's asphalt
			m = W._tmat(0x55575a, "asphalt", 4.0)
		"bordillo":
			m = Tex.mat("granular_concrete", Color(0.84, 0.82, 0.78))
		"acera":            # the pavement's grey slabs
			m = Tex.mat("granite_tile_03", Color(0.82, 0.8, 0.78))
		"vidrio":
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.2, 0.25, 0.29)
			gm.roughness = 0.2
			gm.metallic_specular = 0.6
			m = gm
		"malla":            # a welded mesh fence, see-through
			var tm := StandardMaterial3D.new()
			tm.albedo_color = Color(0.2, 0.42, 0.26, 0.42)
			tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tm.cull_mode = BaseMaterial3D.CULL_DISABLED
			tm.roughness = 0.9
			m = tm
		"foco":
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(1.0, 0.99, 0.95)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.98, 0.92)
			fm.emission_energy_multiplier = 1.4
			m = fm
		"pantalla":
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.1, 0.16, 0.14)
			sm.emission_enabled = true
			sm.emission = Color(0.2, 0.45, 0.35)
			sm.emission_energy_multiplier = 0.5
			m = sm
		"arbusto":
			m = _glow(Tex.mat("granular_concrete", Color(0.33, 0.5, 0.2)), 0.04)
		"tierra":
			m = Tex.mat("granular_concrete", Color(0.48, 0.38, 0.28))
		_:
			return super(key)
	_mats[key] = m
	return m

# ---------------- frames ----------------
## this piece's frame: x along `along` from `o`, z to its right (out of a front, as face() does), floor at `y`
func _frame(o: Vector2, along: Vector2, y: float) -> void:
	level = y
	transform = Transform3D(Basis(Vector3(along.x, 0, along.y), Vector3.UP, Vector3(-along.y, 0, along.x)), Vector3(o.x, y, o.y))

func _mean_ground(pts: Array) -> float:
	var s := 0.0
	for q: Vector2 in pts:
		s += MapData.height(q)
	return s / pts.size()

## the lowest ground under these spots of the frame (where a thing's foot goes down to), a little under it
func _low(pts: Array) -> float:
	var lo := INF
	for q: Vector2 in pts:
		lo = minf(lo, ground(q.x, q.y))
	return lo - 0.25

func _to_frame(w: Vector2) -> Vector2:
	var p := transform.affine_inverse() * Vector3(w.x, 0.0, w.y)
	return Vector2(p.x, p.z)

func _frame_pts(world_pts: Array) -> Array:
	var out: Array = []
	for q: Vector2 in world_pts:
		out.append(_to_frame(q))
	return out

func _on(w: Vector2, lift: float) -> Vector3:
	var f := _to_frame(w)
	return Vector3(f.x, MapData.height(w) - level + lift, f.y)

# ---------------- letters ----------------
static var _bold: SystemFont = null
static func _negrita() -> SystemFont:
	if _bold == null:
		_bold = SystemFont.new()
		_bold.font_names = PackedStringArray(["Arial Black", "Arial", "Liberation Sans"])
		_bold.font_weight = 900
	return _bold

static var _plain_font: SystemFont = null
static func _letra() -> SystemFont:
	if _plain_font == null:
		_plain_font = SystemFont.new()
		_plain_font.font_names = PackedStringArray(["Arial", "Liberation Sans"])
		_plain_font.font_weight = 700
	return _plain_font

## a sign's words on a face of the frame: facing +z, or -z if `back`
func _sign(s: String, at: Vector3, px: int, hex: int, pixel: float, back := false, font: Font = null) -> Label3D:
	var l := _text(s, at, px, hex, pixel)
	if back:
		l.transform = _xf * Transform3D(Basis(Vector3.UP, PI), at)
	l.font = font if font != null else _negrita()
	l.double_sided = false
	return l

# ---------------- walls ----------------
## A wall from a to b (the frame's own x, z; seen from outside a is its left end) from y0 to y1, of `key`, with its
## holes (Rect2 along it: x, y, w, h) left open; a plinth of `foot` up to `foot_h` (0: none) a little proud of it.
## Leaves the wall's frame set (face()), for what goes in its holes; returns its length.
func _wall(a: Vector2, b: Vector2, y0: float, y1: float, holes: Array, key, foot = null, foot_h := 0.0) -> float:
	var ln := face(a, b)
	masonry(0.0, ln, y0, y1, holes, [], key, key)
	if foot != null and foot_h > 0.0:
		var x := 0.0
		var cuts: Array = []
		for r: Rect2 in holes:
			if r.position.y < foot_h:
				cuts.append(r)
		cuts.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
		for r: Rect2 in cuts:
			if r.position.x - x > 0.01:
				plinth(x, r.position.x, foot_h, foot_h, foot, 0.03, y0)
			x = r.end.x
		if ln - x > 0.01:
			plinth(x, ln, foot_h, foot_h, foot, 0.03, y0)
	return ln

## a window in its hole, its roller shutter down to `shut` of it (0..1) and the box of the shutter over it
func _window_shut(r: Rect2, shut: float, slat: int, frame := 0xf1efe9) -> void:
	window(r, frame, 0x1f2a33, 1)
	if shut > 0.0:
		var hh := r.size.y * shut
		box(r.position.x + 0.03, r.end.y - hh, -DEEP + 0.13, r.size.x - 0.06, hh, 0.03, slat)
		var k := int(hh / 0.06)
		for i in range(1, k):
			box(r.position.x + 0.03, r.end.y - hh + i * 0.06, -DEEP + 0.16, r.size.x - 0.06, 0.008, 0.006, slat - 0x0a0a0a)
	box(r.position.x - 0.04, r.position.y - 0.046, -0.02, r.size.x + 0.08, 0.05, 0.1, 0xd8d2c6)      # the sill (2 cm into the reveal, its top 4 mm over the reveal's)

## a door leaf at the back of its hole, panelled
func _door_leaf(r: Rect2, hex: int, glass := false) -> void:
	var z := -DEEP + 0.08
	box(r.position.x + 0.02, r.position.y, z - 0.05, r.size.x - 0.04, r.size.y - 0.02, 0.05, hex)
	if glass:
		box(r.position.x + 0.14, r.position.y + 0.9, z + 0.003, r.size.x - 0.28, r.size.y - 1.15, 0.01, "vidrio")
	else:
		for k in range(2):
			var py := r.position.y + 0.25 + k * (r.size.y - 0.4) / 2.0
			box(r.position.x + 0.14, py, z + 0.003, r.size.x - 0.28, (r.size.y - 0.75) / 2.0, 0.012, hex - 0x0d0d0d)
	box(r.end.x - 0.16, r.position.y + 1.0, z + 0.01, 0.05, 0.14, 0.05, 0xb6b2a6)                    # the handle

# ---------------- roofs ----------------
## The rings of a convex plot moved out (or in) edge by edge: `dists[i]` for the edge from pts[i] to pts[i + 1]
## (> 0 outward); each corner where the two moved edges meet.
static func offset_ring(pts: Array, dists: Array) -> Array:
	var n := pts.size()
	var c := Vector2.ZERO
	for q: Vector2 in pts:
		c += q / n
	var lines: Array = []
	for i in range(n):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		var d := (b - a).normalized()
		var nn := Vector2(d.y, -d.x)
		if nn.dot((a + b) / 2.0 - c) < 0.0:
			nn = -nn
		lines.append([a + nn * float(dists[i]), d])
	var out: Array = []
	for i in range(n):
		var l0: Array = lines[(i - 1 + n) % n]
		var l1: Array = lines[i]
		var p: Vector2 = l0[0]
		var r: Vector2 = l0[1]
		var q: Vector2 = l1[0]
		var s: Vector2 = l1[1]
		var den := r.cross(s)
		if absf(den) < 1e-6:
			out.append(q)
			continue
		out.append(p + r * ((q - p).cross(s) / den))
	return out

## A tiled roof round a convex plot (the frame's x, z): its eaves `out` beyond the walls at height `y` (0 on the edges
## listed in `tight`: a party wall), rising `rise` over `band` metres in, a flat top inside of `top_key`; the soffit
## under the eaves of `soffit`. Returns the top's ring.
func _band_roof(pts: Array, y: float, band: float, rise: float, out: float, tight: Array, top_key, soffit) -> Array:
	var outs: Array = []
	var ins: Array = []
	var zeros: Array = []
	for i in range(pts.size()):
		outs.append(0.0 if i in tight else out)
		ins.append(-band)
		zeros.append(0.0)
	var eave := offset_ring(pts, outs)
	var inner := offset_ring(pts, ins)
	var n := pts.size()
	for i in range(n):
		var j := (i + 1) % n
		var e0: Vector2 = eave[i]
		var e1: Vector2 = eave[j]
		var i0: Vector2 = inner[i]
		var i1: Vector2 = inner[j]
		roof([Vector3(e0.x, y, e0.y), Vector3(e1.x, y, e1.y), Vector3(i1.x, y + rise, i1.y), Vector3(i0.x, y + rise, i0.y)])
		ridge(Vector3(e0.x, y, e0.y), Vector3(i0.x, y + rise, i0.y))
		if not (i in tight):                    # the soffit, from the wall to the eaves' edge, and the edge's board
			var w0: Vector2 = pts[i]
			var w1: Vector2 = pts[j]
			quad(Vector3(w0.x, y - 0.012, w0.y), Vector3(w1.x, y - 0.012, w1.y), Vector3(e1.x, y - 0.012, e1.y), Vector3(e0.x, y - 0.012, e0.y), soffit, Vector3.DOWN)
			var d := (e1 - e0).normalized()
			var nn := Vector2(d.y, -d.x)
			if nn.dot((e0 + e1) / 2.0 - (w0 + w1) / 2.0) < 0.0:
				nn = -nn
			var f0 := e0 + nn * 0.012
			var f1 := e1 + nn * 0.012
			quad(Vector3(f0.x, y - 0.14, f0.y), Vector3(f1.x, y - 0.14, f1.y), Vector3(f1.x, y + 0.03, f1.y), Vector3(f0.x, y + 0.03, f0.y), soffit, Vector3(nn.x, 0, nn.y))
	var top := PackedVector2Array()
	for q: Vector2 in inner:
		top.append(q)
	flat(top, y + rise - 0.004, top_key)
	return inner

# ---------------- ground ----------------
## the streets' asphalt round `mid` (within `reach`), each stretch a capsule on the map, `grow` wider than drawn
func _caps(mid: Vector2, reach: float, grow := 0.0) -> Array:
	var out: Array = []
	for sg in MapData.segs:
		if int(sg.road["k"]) != 0:
			continue
		if MapData.seg_point(sg, mid).distance_to(mid) > reach:
			continue
		var d: Vector2 = sg.b - sg.a
		if d.length() < 0.01:
			continue
		var hw: float = MapData.fitted_hw(sg) + grow
		var th := atan2(d.y, d.x)
		var poly := PackedVector2Array()
		for k in range(9):
			var t := th - PI / 2.0 + PI * k / 8.0
			poly.append(sg.b + Vector2(cos(t), sin(t)) * hw)
		for k in range(9):
			var t := th + PI / 2.0 + PI * k / 8.0
			poly.append(sg.a + Vector2(cos(t), sin(t)) * hw)
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
		out.append(poly)
	return out

static func ccw(pts: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Vector2 in pts:
		p.append(q)
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

## a polygon on the map laid over the ground `lift` up, cut on the relief's own cells so that it follows the ground;
## how many square metres it laid (as estacion.gd's)
func _lay_map(wpoly: PackedVector2Array, lift: float, key) -> float:
	var laid := 0.0
	if wpoly.size() < 3:
		return laid
	pieces += 1
	if Geometry2D.is_polygon_clockwise(wpoly):
		wpoly.reverse()
	var bx := Rect2(wpoly[0], Vector2.ZERO)
	for q in wpoly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(int(floor((bx.position.x - MapData.rx0) / g)), int(floor((bx.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((bx.position.y - MapData.rz0) / g)), int(floor((bx.end.y - MapData.rz0) / g)) + 1):
			var cell := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for facet in [PackedVector2Array([cell, cell + Vector2(g, 0), cell + Vector2(g, g)]), PackedVector2Array([cell, cell + Vector2(g, g), cell + Vector2(0, g)])]:
				if Geometry2D.is_polygon_clockwise(facet):
					facet.reverse()
				for piece in Geometry2D.intersect_polygons(wpoly, facet):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					var idx := Geometry2D.triangulate_polygon(piece)
					if idx.is_empty():                         # (a piece that will not triangulate, a sliver touching itself: Delaunay over its
						var dl := Geometry2D.triangulate_delaunay(piece)   # corners, keeping the triangles whose middle is inside it --
						for t in range(0, dl.size(), 3):                   # decompose_polygon_in_convex failed on these and left holes)
							var p0: Vector2 = piece[dl[t]]
							var p1: Vector2 = piece[dl[t + 1]]
							var p2: Vector2 = piece[dl[t + 2]]
							var ar := absf((p1 - p0).cross(p2 - p0)) / 2.0
							if ar < 0.0001 or not Geometry2D.is_point_in_polygon((p0 + p1 + p2) / 3.0, piece):
								continue
							tri(_on(p0, lift), _on(p1, lift), _on(p2, lift), key, Vector3.UP)
							laid += ar
						continue
					for t in range(0, idx.size(), 3):
						tri(_on(piece[idx[t]], lift), _on(piece[idx[t + 1]], lift), _on(piece[idx[t + 2]], lift), key, Vector3.UP)
						laid += absf((piece[idx[t + 1]] - piece[idx[t]]).cross(piece[idx[t + 2]] - piece[idx[t]])) / 2.0
	return laid

## no random furniture on that ground, no car parked at random (world.sin_muebles), in bands two metres deep
func _no_furniture(ground_poly: PackedVector2Array) -> void:
	if W.get("sin_muebles") == null or ground_poly.size() < 3:
		return
	var lo := ground_poly[0]
	var hi := ground_poly[0]
	for q in ground_poly:
		lo = lo.min(q)
		hi = hi.max(q)
	var z := lo.y
	while z < hi.y:
		var mid := z + 1.0
		var x0 := INF
		var x1 := -INF
		for part: PackedVector2Array in Geometry2D.intersect_polygons(ground_poly, PackedVector2Array([Vector2(lo.x - 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid + 0.01), Vector2(lo.x - 1.0, mid + 0.01)])):
			for q in part:
				x0 = minf(x0, q.x)
				x1 = maxf(x1, q.x)
		if x1 - x0 > 1.0:
			W.sin_muebles.append(Rect2(Vector2(x0 + 0.3, z), Vector2(x1 - x0 - 0.6, 2.0)))
		z += 2.0

func _outer(list: Array) -> Array:
	var out: Array = []
	for p: PackedVector2Array in list:
		if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
			out.append(p)
	return out

func _minus(polys: Array, cutters: Array) -> Array:
	for c: PackedVector2Array in cutters:
		var kept: Array = []
		for p: PackedVector2Array in polys:
			kept.append_array(_cut(p, c))
		polys = kept
	return polys

## one piece less one cutter; a cutter wholly inside splits the piece through its middle first (estacion.gd's)
func _cut(p: PackedVector2Array, c: PackedVector2Array, depth := 0) -> Array:
	var res := Geometry2D.clip_polygons(p, c)
	var hole := false
	for r in res:
		if Geometry2D.is_polygon_clockwise(r):
			hole = true
	if not hole or depth > 3:
		return _outer(res)
	var lo := c[0]
	var hi := c[0]
	for q in c:
		lo = lo.min(q)
		hi = hi.max(q)
	var mx := (lo.x + hi.x) / 2.0
	var out: Array = []
	for half in [PackedVector2Array([Vector2(mx - 1e5, -1e5), Vector2(mx, -1e5), Vector2(mx, 1e5), Vector2(mx - 1e5, 1e5)]), PackedVector2Array([Vector2(mx, -1e5), Vector2(mx + 1e5, -1e5), Vector2(mx + 1e5, 1e5), Vector2(mx, 1e5)])]:
		for h: PackedVector2Array in _outer(Geometry2D.intersect_polygons(p, half)):
			out.append_array(_cut(h, c, depth + 1))
	return out

## A low wall with a welded mesh fence on it, on the map from a to b: the wall `low` high of `wall_hex`, the mesh up to
## `tall` over the ground, posts every 2.5 m; stepped in runs as the ground falls. Solid.
func _fence(a: Vector2, b: Vector2, low: float, tall: float, wall_hex: int, post_hex := 0x2f5a3a) -> void:
	var ln := a.distance_to(b)
	if ln < 0.05:
		return
	var n := maxi(1, int(ceil(ln / 2.5)))
	var d := (b - a) / ln
	for i in range(n):
		var p0 := a + d * (ln * i / n)
		var p1 := a + d * (ln * (i + 1) / n)
		var f0 := _to_frame(p0)
		var f1 := _to_frame(p1)
		var g := minf(MapData.height(p0), MapData.height(p1)) - level
		var top := maxf(MapData.height(p0), MapData.height(p1)) - level + low
		var keep := _xf
		face(f0, f1, 0.0)
		var run := f0.distance_to(f1)
		box(0.0, g - 0.3, -0.12, run + (0.0 if i < n - 1 else 0.0), top - g + 0.3, 0.24, wall_hex)
		box(-0.004, top, -0.135, run + 0.008, 0.04, 0.27, 0xb9b3a7)                                 # its coping
		quad(Vector3(0.0, top + 0.06, 0.0), Vector3(run, top + 0.06, 0.0), Vector3(run, top + tall, 0.0), Vector3(0.0, top + tall, 0.0), "malla", Vector3(0, 0, 1))
		for yy: float in [top + 0.06, top + tall * 0.45, top + tall - 0.03]:
			box(0.0, yy, -0.012, run, 0.03, 0.024, post_hex)
		box(-0.03, top + 0.04, -0.03, 0.06, tall + 0.02, 0.06, post_hex)
		_xf = keep
		solid(Vector3((f0.x + f1.x) / 2.0, (g + top + tall) / 2.0, (f0.y + f1.y) / 2.0), Vector3(run, top + tall - g, 0.24), -atan2(f1.y - f0.y, f1.x - f0.x))
	home()
	feet.append(a)
	feet.append(b)
