extends "res://scripts/parcela.gd"
## The walls of the Camino Hondo (the user, 23 Dec 2026: «Seguimos, ponte con las tapias del Camino Hondo»; for 0.6.3).
## It was a lane between open fields, with a white house that is not there. From Street View (November 2024) and the
## IGN's aerial photo:
##   north-east: a big yard behind a hundred metres of bare breeze-block wall, with the gable of a hut flush in it, a
##               green gate at its top corner, a grey one at the bottom, and the long sheds inside;
##   south-west: a front of concrete panels with two sheet gates, an empty plot, a cement shed, the opening that goes
##               to a brick warehouse; then the old stores that Texturas built (casas_calles.gd: cho_13, cho_11).
## The buildings stand on Catastro's plots, so their collision is the map's own: world.gd only leaves two automatic
## ones unpainted, and the hut and sheds of "cho_30" are built here instead of in casas_calles.gd.
## The frame is the map itself: x east, z south, y the world's own height.

const LOT_TOP := Vector2(364.7, -381.0)          # the yard's corner by the green gate
const HUT_A := Vector2(380.9, -359.68)           # the hut's gable, flush with the wall
const HUT_B := Vector2(384.17, -355.84)
const LOT_END := Vector2(406.9, -328.9)          # the corner by the grey gate
const FRONT_END := Vector2(417.0, -329.9)
const GATE_TOP := Vector2(364.5, -385.5)
const LEAN_TO := [Vector2(413.4,-336.1), Vector2(417.39,-334.72), Vector2(415.99,-330.72), Vector2(412.43,-330.28)]

# The map supplies the actual collision of this store. Pull its inner end
# back with the visible wall, leaving room behind the open grey leaves.
static func align_store(outlines: Array) -> void:
	if MapData.town != "":
		return
	for i in outlines.size():
		var ring: PackedVector2Array = outlines[i]
		if ring.size()==4 and ring[0]==Vector2(410.62,-330.02) and ring[3]==Vector2(412.8,-336.34):
			outlines[i] = PackedVector2Array([LEAN_TO[3],LEAN_TO[2],LEAN_TO[1],LEAN_TO[0]])
			return

## the yard's other sides (the sheds close the rest)
const WEST := [Vector2(395.3, -430.3), Vector2(373.3, -418.2), Vector2(369.7, -411.0), GATE_TOP]
const EAST := [Vector2(434.14, -382.68), Vector2(443.02, -408.11)]
const SOUTH := [Vector2(418.75, -338.63), FRONT_END]
## the front of panels across the road: its south-east end, its north-west one, and where its side meets the shed's
const PANELS := [Vector2(361.9, -367.7), Vector2(352.0, -377.1)]
const PANELS_IN := Vector2(357.0, -356.85)
const SHUT_TAG := Vector2(357.09, -367.61)       # the wall of the peñas' paint (props.gd) that the panels left inside the yard
const PLOT_WALL := [Vector2(365.4, -351.8), Vector2(357.15, -356.75)]

const SHED := [Vector2(365.52, -351.65), Vector2(372.89, -349.55), Vector2(371.67, -345.51), Vector2(369.77, -344.76), Vector2(363.61, -345.55)]
const NAVE := [Vector2(377.45, -333.45), Vector2(364.24, -337.69), Vector2(357.26, -316.16), Vector2(369.62, -310.76)]

const TRACK := [Vector2(412.6, -322.4), Vector2(420.6, -334.6), Vector2(431.5, -361.5), Vector2(438.2, -379.0), Vector2(447.8, -403.0), Vector2(449.4, -417.0), Vector2(448.0, -431.0)]
const POLES := [Vector2(378.6, -367.0), Vector2(396.7, -343.6), Vector2(412.2, -329.72), Vector2(422.2, -344.8)]

const HIDDEN := {
	Vector4(365.52, -351.65, 372.89, -349.55): true, Vector4(372.89, -349.55, 371.67, -345.51): true,
	Vector4(371.67, -345.51, 369.77, -344.76): true, Vector4(369.77, -344.76, 363.61, -345.55): true,
	Vector4(363.61, -345.55, 365.52, -351.65): true, Vector4(377.45, -333.45, 369.62, -310.76): true,
	Vector4(369.62, -310.76, 357.26, -316.16): true, Vector4(357.26, -316.16, 364.24, -337.69): true,
	Vector4(364.24, -337.69, 377.45, -333.45): true,
}
static func hides(ends: Vector4) -> bool:
	return HIDDEN.has(ends) and MapData.town == ""
static func hides_roof(r: Array) -> bool:
	return MapData.town == "" and Vector2(r[2], r[3]).distance_to(Vector2(377.4, -333.4)) < 0.1
static func hides_gable(r: Array) -> bool:
	return MapData.town == "" and Vector2(r[0], r[1]).distance_to(Vector2(368.2, -347.6)) < 0.1

# the sides of its sheds that can be reached on foot, for the test: along the track, and the one at the top but for where its neighbour leans on it
const SHED_FRONTS := [
	[Vector2(418.75, -338.63), Vector2(429.4, -369.1)], [Vector2(429.05, -368.1), Vector2(434.14, -382.68)],
	[Vector2(434.14, -382.68), Vector2(427.71, -384.91)], [Vector2(395.5, -430.12), Vector2(426.72, -419.63)],
	[Vector2(426.72, -419.63), Vector2(426.48, -415.6)], [Vector2(426.14, -409.7), Vector2(425.94, -406.3)], [Vector2(392.1, -418.87), Vector2(395.5, -430.12)],
]
const TALL := 2.15                    # the block walls
const THICK := 0.2
const POST := 0x8b99a8
const ZINC := 0x7f8486

var lane: Array = []                  # the road's stretches, [a, b, half width], from the top down
var runs: Array = []                  # every wall built: [a, b], for the self-test
var masts: Array = []
var poles: Array = []
var gates: Array = []

func build(world) -> void:
	W = world
	name = "CaminoHondo"
	what = "the walls of the Camino Hondo"
	set_meta("weeds_by_ring", true)          # (matojos.gd: the box round all this would leave the open fields bare)
	W.add_child(self)
	_mats["bloque"] = _glow(_blocks(Color(1.13, 1.06, 0.94)), 0.1)
	_mats["bloque_claro"] = _glow(_blocks(Color(1.32, 1.27, 1.17)), 0.1)
	_mats["ladrillo"] = Tex.mat("medieval_red_brick", Color(1.0, 0.7, 0.56))
	_mats["crema"] = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.87, 0.7)), 0.08)
	_mats["cemento"] = Tex.mat("painted_plaster_wall", Color(0.74, 0.71, 0.66))
	_mats["fibro"] = _sheets(Color.WHITE)
	_mats["chapa_verde"] = _sheets(Color(0.42, 0.72, 0.68))
	_mats["tierra_hondo"] = W._tmat(0xa98d6b, "tierra", 2.9)
	_mats["tierra_senda"] = W._tmat(0xc6b08c, "tierra", 3.7)
	_mats["rodera"] = W._tmat(0xd3c09f, "tierra", 2.3)
	_mats["cemento_viejo"] = W._tmat(0xc4baa6, "asphalt", 3.4)
	for sg in MapData.segs:
		if String(sg.road["n"]) == "Camino Hondo":
			lane.append([sg.a, sg.b, MapData.fitted_hw(sg)])
	_ground()
	_commit()
	for c in get_children():
		if c is MeshInstance3D:
			MapData.slabs_add(c.mesh, transform * c.transform)
	_yard_walls()
	_hut()
	_yard_sheds()
	_panels_front()
	_shed()
	_warehouse()
	for p: Vector2 in POLES:
		_pole(p)
	_wires()
	_weeds()
	home()
	_commit()
	for door in gates:
		_leaves(door)
	_lamps()

# ---------------- materials ----------------
## Breeze blocks of 40 x 20 cm: 1.6 m of wall each way (its UVs are in those units), made once with whole rectangles
static var _block_tex: ImageTexture = null
static func _blocks(tint: Color) -> StandardMaterial3D:
	if _block_tex == null:
		var rng := RandomNumberGenerator.new()
		rng.seed = 2024
		var img := Image.create(256, 256, false, Image.FORMAT_RGB8)
		img.fill(Color(0.43, 0.405, 0.36))
		for row in 8:
			for k in 4:
				var v := rng.randf_range(-0.045, 0.045)
				var c := Color(0.665 + v, 0.63 + v, 0.565 + v * 0.9)
				var x := k * 64 + (32 if row % 2 else 0)
				for part in ([[x, 62]] if x + 64 <= 256 else [[x, 256 - x], [0, x + 62 - 256]]):
					img.fill_rect(Rect2i(part[0], row * 32, part[1], 30), c)
				for i in 26:                     # the grain of the cement
					var at := Vector2i((x + rng.randi_range(1, 58)) % 254, row * 32 + rng.randi_range(1, 27))
					img.fill_rect(Rect2i(at, Vector2i(2, 1)), c * rng.randf_range(0.84, 1.1))
		img.generate_mipmaps()
		_block_tex = ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = _block_tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = 1.0
	return m

## corrugated sheets, as the town's sheds have them (casas.gd's own picture)
static func _sheets(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = load("res://scripts/casas.gd")._uralita_tex()
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

# ---------------- helpers ----------------
static func _h(p: Vector2) -> float:
	return MapData.height(p)

## the lowest and the highest ground from one spot to another
static func _span(a: Vector2, b: Vector2) -> Vector2:
	var out := Vector2(INF, -INF)
	for i in 5:
		var y := _h(a.lerp(b, i / 4.0))
		out = Vector2(minf(out.x, y), maxf(out.y, y))
	return out

## a flat piece of block wall in the frame being built, its courses counted down from the top; both faces and the ends
func _block_box(x0: float, x1: float, lo: float, top: float, thick: float, key = "bloque") -> void:
	var u := (x1 - x0) / 1.6
	var v := (top - lo) / 1.6
	var z := thick / 2.0
	pieces += 1
	var uv := [Vector2(0, v), Vector2(u, v), Vector2(u, 0), Vector2(0, 0)]
	for s: float in [1.0, -1.0]:
		quad(Vector3(x0, lo, s * z), Vector3(x1, lo, s * z), Vector3(x1, top, s * z), Vector3(x0, top, s * z), key, Vector3(0, 0, s), uv)
	var w := thick / 1.6
	quad(Vector3(x0, top, -z), Vector3(x1, top, -z), Vector3(x1, top, z), Vector3(x0, top, z), key, Vector3.UP, [Vector2(0, 0.01), Vector2(u, 0.01), Vector2(u, 0.09), Vector2(0, 0.09)])
	for q: Array in [[x0, -1.0], [x1, 1.0]]:
		quad(Vector3(q[0], lo, -z), Vector3(q[0], lo, z), Vector3(q[0], top, z), Vector3(q[0], top, -z), key, Vector3(q[1], 0, 0), [Vector2(0, v), Vector2(w, v), Vector2(w, 0), Vector2(0, 0)])

## A stretch of block wall that goes down with the ground in steps, a pier at each: `tall` over the middle of its
## panel. `foot`: the strip of reddish rubble along its bottom, on the side it is seen from (a on the left).
func _tapia(a: Vector2, b: Vector2, tall := TALL, foot := true, key = "bloque", step := 6.2) -> void:
	var ln := a.distance_to(b)
	var n := maxi(1, roundi(ln / step))
	for i in n:
		var p := a.lerp(b, float(i) / n)
		var q := a.lerp(b, float(i + 1) / n)
		var y := _span(p, q)
		var top := (y.x + y.y) / 2.0 + tall
		var run := face(p, q)
		_block_box(0.0, run, y.x - 0.45, top, THICK, key)
		if i > 0:                                # the pier where two panels meet, as high as the higher one
			var up := maxf(top, _span(a.lerp(b, float(i - 1) / n), p).dot(Vector2(0.5, 0.5)) + tall)
			box(-0.2, y.x - 0.45, -THICK / 2.0 - 0.025, 0.4, up - y.x + 0.47, THICK + 0.05, 0x9f978a)
		if foot:
			box(0.21, y.x - 0.45, 0.0, run - 0.42, y.x + 0.12 - y.x + 0.45, THICK / 2.0 + 0.05, 0xa9846a)
			box(run * 0.3, y.x - 0.43, 0.02, run * 0.45, 0.43 + 0.24, THICK / 2.0 + 0.012, 0x9c7259)
		solid(_xf * Vector3(run / 2.0, (y.x + top) / 2.0, 0.0), Vector3(run + 0.1, top - y.x + 0.9, THICK), _xf.basis.get_euler().y)
	home()
	runs.append([a, b])

## a gate of ribbed sheet with its frame and its wicket, in the frame being built
func _gate(x: float, y: float, w: float, h: float, hex: int, wicket := true) -> void:
	box(x, y, -0.04, w, h, 0.08, hex)
	var n := roundi(w / 0.24)
	for i in n:
		box(x + w * (i + 0.5) / n - 0.02, y + 0.05, 0.04, 0.04, h - 0.1, 0.02, hex - 0x080808)
	for r: Rect2 in [Rect2(x, y + h - 0.07, w, 0.07), Rect2(x, y, w, 0.07), Rect2(x, y, 0.07, h), Rect2(x + w - 0.07, y, 0.07, h), Rect2(x + w / 2.0 - 0.035, y, 0.07, h)]:
		box(r.position.x, r.position.y, 0.0, r.size.x, r.size.y, 0.072, hex + 0x0c0c0c)
	if wicket:
		box(x + w / 2.0 + 0.95, y + 0.1, 0.0, 0.05, 1.95, 0.075, hex + 0x0c0c0c)
		box(x + w / 2.0 + 0.8, y + 1.0, 0.04, 0.09, 0.14, 0.06, 0xc9b678)

## A building on four corners, the ridge from the middle of p0-p1 to the middle of p2-p3: its walls from under the
## ground up to the eaves, the two gables, and the roof with its overhang
func _barn(p: Array, eave: float, rise: float, wall_key, roof_key) -> void:
	home()
	pieces += 1
	var mid := Vector2.ZERO
	var lo := INF
	for q: Vector2 in p:
		mid += q / 4.0
		lo = minf(lo, _h(q))
	lo -= 0.45
	var r0: Vector2 = ((p[0] as Vector2) + p[1]) / 2.0
	var r1: Vector2 = ((p[2] as Vector2) + p[3]) / 2.0
	for i in 4:
		var a: Vector2 = p[i]
		var b: Vector2 = p[(i + 1) % 4]
		var out := (b - a).orthogonal().normalized()
		if out.dot((a + b) / 2.0 - mid) < 0.0:
			out = -out
		var nn := Vector3(out.x, 0, out.y)
		var u := a.distance_to(b) / 1.6
		var v := (eave - lo) / 1.6
		var laid: bool = String(wall_key).begins_with("bloque")      # (the blocks go by their UVs; the rest by the wall's own place)
		quad(Vector3(a.x, lo, a.y), Vector3(b.x, lo, b.y), Vector3(b.x, eave, b.y), Vector3(a.x, eave, a.y), wall_key, nn, [Vector2(0, v), Vector2(u, v), Vector2(u, 0), Vector2(0, 0)] if laid else null)
		if i % 2 == 0:
			var r := r0 if i == 0 else r1
			tri(Vector3(a.x, eave, a.y), Vector3(b.x, eave, b.y), Vector3(r.x, eave + rise, r.y), wall_key, nn, [Vector2(0, 0), Vector2(u, 0), Vector2(u / 2.0, -rise / 1.6)] if laid else null)
	var along := (r1 - r0).normalized()
	for side: Array in [[p[1], p[2]], [p[0], p[3]]]:
		var a: Vector2 = side[0]
		var b: Vector2 = side[1]
		var half := (a.distance_to(r0) + b.distance_to(r1)) / 2.0
		var oa := a + (a - r0).normalized() * 0.28 - along * 0.18
		var ob := b + (b - r1).normalized() * 0.28 + along * 0.18
		var drop := rise * 0.28 / half
		var ra := r0 - along * 0.18
		var rb := r1 + along * 0.18
		roof([Vector3(ra.x, eave + rise + 0.05, ra.y), Vector3(rb.x, eave + rise + 0.05, rb.y), Vector3(ob.x, eave + 0.05 - drop, ob.y), Vector3(oa.x, eave + 0.05 - drop, oa.y)], roof_key)
	bar(Vector3(r0.x, eave + rise + 0.05, r0.y), Vector3(r1.x, eave + rise + 0.05, r1.y), 0.3, 0.06, 0xa39d92)

## the road's edge at every bend, `off` metres from the asphalt; side 1 north-east, -1 south-west
func _kerb(side: int, off: float, from: float, to: float) -> PackedVector2Array:
	var pts: Array = [lane[0][0]]
	for q: Array in lane:
		pts.append(q[1])
	var out := PackedVector2Array()
	for i in pts.size():
		var p: Vector2 = pts[i]
		var d := Vector2.ZERO
		if i > 0:
			d += (p - pts[i - 1]).normalized()
		if i < pts.size() - 1:
			d += ((pts[i + 1] as Vector2) - p).normalized()
		d = d.normalized()
		var n := Vector2(-d.y, d.x)                 # (to one side; the north-east is where x grows and z falls)
		if n.dot(Vector2(1, -1)) < 0.0:
			n = -n
		out.append(p + n * side * (float(lane[mini(i, lane.size() - 1)][2]) + off))
	var fine := PackedVector2Array()
	for i in range(1, out.size()):
		var n := ceili(out[i - 1].distance_to(out[i]) / 2.0)
		for k in n:
			var q := out[i - 1].lerp(out[i], float(k) / n)
			if q.x >= from and q.x <= to:
				fine.append(q)
	return fine

# ---------------- the ground ----------------
const PAVED := 1.95                   # how wide the town's own pavement sheet is here

func _ground() -> void:
	# the old cement of both pavements, over the white slabs, from the crossing up to where the fields begin
	for side: int in [1, -1]:
		var to := 419.5 if side > 0 else 392.5       # (Texturas's stores further down have the street's own pavement)
		var near := Array(_kerb(side, 0.05, 318.0, to))
		var far := Array(_kerb(side, PAVED, 318.0, to))
		far.reverse()
		paved += _lay_map(ccw(near + far), 0.022, "cemento_viejo")
	# earth from the pavement to the foot of the walls
	var edge := Array(_kerb(1, PAVED, 352.0, 419.5))
	if (edge[0] as Vector2).x > (edge[-1] as Vector2).x:
		edge.reverse()
	paved += _lay_map(ccw(edge + [Vector2(417.4, -329.6), LOT_END, HUT_B, HUT_A, LOT_TOP, GATE_TOP, Vector2(358.0, -388.0)]), 0.018, "tierra_hondo")
	_bank([GATE_TOP, Vector2(358.0, -388.0), edge[0]], Vector2(-0.5, -0.86))
	edge = Array(_kerb(-1, PAVED, 341.5, 392.5))
	if (edge[0] as Vector2).x > (edge[-1] as Vector2).x:
		edge.reverse()
	# the plot between the panels and the shed, and the opening to the warehouse
	paved += _lay_map(ccw(edge + [Vector2(389.6, -334.5), Vector2(381.3, -345.3), Vector2(373.0, -349.4), Vector2(365.4, -351.7), Vector2(357.1, -356.8), Vector2(361.8, -367.6), PANELS[1], Vector2(344.5, -383.3)]), 0.018, "tierra_hondo")
	paved += _lay_map(ccw([Vector2(373.0, -349.4), Vector2(381.3, -345.3), Vector2(377.5, -333.5), Vector2(364.2, -337.8), Vector2(348.0, -342.6), Vector2(348.4, -349.0), Vector2(363.6, -345.5), Vector2(369.8, -344.7), Vector2(371.7, -345.5)]), 0.014, "cemento_viejo")
	_bank([Vector2(364.2, -337.8), Vector2(348.0, -342.6)], Vector2(0.28, 0.96))
	_bank([Vector2(348.0, -342.6), Vector2(348.4, -349.0)], Vector2(-1.0, 0.0))
	# the track up the back of the yard, with its two ruts
	for q: Array in [[2.1, 0.0, "tierra_senda", 0.02], [0.34, 0.85, "rodera", 0.034], [0.34, -0.85, "rodera", 0.034]]:
		_ribbon(q[0], q[1], q[2], q[3])
	_no_furniture(ccw([Vector2(340.0, -391.0), Vector2(364.0, -387.0), Vector2(419.0, -330.0), Vector2(419.0, -312.0), Vector2(396.0, -329.0), Vector2(364.0, -334.0), Vector2(340.0, -384.0)]))

## earth from the edge of what is laid down to the field, which is drawn 0.18 m under the ground you walk on
func _bank(pts: Array, out: Vector2, key = "tierra_hondo") -> void:
	home()
	for i in range(1, pts.size()):
		var n := ceili((pts[i - 1] as Vector2).distance_to(pts[i]) / 2.0)
		for k in n:
			var a := (pts[i - 1] as Vector2).lerp(pts[i], float(k) / n)
			var b := (pts[i - 1] as Vector2).lerp(pts[i], float(k + 1) / n)
			tri(MapData.at(a, 0.018), MapData.at(b, 0.018), MapData.at(b + out * 0.9, -0.24), key, Vector3.UP)
			tri(MapData.at(a, 0.018), MapData.at(b + out * 0.9, -0.24), MapData.at(a + out * 0.9, -0.24), key, Vector3.UP)

func _ribbon(half: float, off: float, key, lift: float) -> void:
	var pts := PackedVector2Array()
	for i in TRACK.size() - 1:
		var a: Vector2 = TRACK[i]
		var b: Vector2 = TRACK[i + 1]
		for k in 4:
			pts.append(a.cubic_interpolate(b, TRACK[maxi(0, i - 1)], TRACK[mini(TRACK.size() - 1, i + 2)], k / 4.0))
	pts.append(TRACK[-1])
	var le := PackedVector2Array()
	var ri := PackedVector2Array()
	for i in pts.size():
		var n := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized().orthogonal()
		var wob := 0.18 * sin(i * 1.9) * minf(half, 1.0)
		le.append(pts[i] + n * (off + half + wob))
		ri.append(pts[i] + n * (off - half + wob * 0.6))
	for i in range(1, pts.size()):
		paved += _lay_map(ccw([le[i - 1], le[i], ri[i], ri[i - 1]]), lift, key)
		if half > 1.0:
			for q: Array in [[le[i - 1], le[i]], [ri[i - 1], ri[i]]]:
				_bank(q, (((q[0] as Vector2) - pts[i - 1]).normalized()), key)

# ---------------- the yard ----------------
func _yard_walls() -> void:
	_tapia(LOT_TOP, HUT_A)
	_tapia(HUT_B, LOT_END)
	for i in range(1, WEST.size()):
		_tapia(WEST[i - 1], WEST[i], 2.05, false)
	_tapia(EAST[0], EAST[1], 2.05, false)
	_tapia(SOUTH[0], SOUTH[1], 2.0, false)
	# the green gate, between two rendered piers
	var y := _span(GATE_TOP, LOT_TOP)
	var ln := face(GATE_TOP, LOT_TOP)
	for x: float in [0.0, ln - 0.45]:
		box(x, y.x - 0.45, -0.24, 0.45, y.y + 2.55 - y.x + 0.45, 0.48, "cemento")
		box(x - 0.03, y.y + 2.55, -0.27, 0.51, 0.06, 0.54, 0xb2aa9b)
	for x in [.225, ln-.225]:
		solid(_xf * Vector3(x,y.y+1.15,-.24),Vector3(.45,3.0,.48),_xf.basis.get_euler().y)
	_door(ln, .45, y, 2.2, 0x2f7d3c)
	runs.append([GATE_TOP, LOT_TOP])
	# the bottom end: a pale stretch, the grey gate, and another
	var run := LOT_END.distance_to(FRONT_END)
	var g0 := LOT_END.lerp(FRONT_END, 1.4 / run)
	var g1 := LOT_END.lerp(FRONT_END, 5.1 / run)
	_tapia(LOT_END, g0, 2.35, false, "bloque_claro")
	_tapia(g1, FRONT_END, 2.35, false, "bloque_claro")
	y = _span(g0, g1)
	ln = face(g0, g1)
	_door(ln, 0.0, y, 2.1, 0x6b7476)
	box(ln - 0.02, y.x - 0.4, -0.14, 0.24, y.y + 2.55 - y.x + 0.4, 0.28, 0x6a5a4c)
	solid(_xf * Vector3(ln+.10,y.y+1.1,-.14),Vector3(.24,3.0,.28),_xf.basis.get_euler().y)
	runs.append([g0, g1])
	home()

# Both doors open inwards. Make each leaf about its hinge, so the sheet,
# latch and collision share one transform even partway through the swing.
func _door(length: float, post: float, y: Vector2, height: float, colour: int) -> void:
	var c := _xf * Vector3(length*.5, y.x+.05, 0)
	var check := PhysicsShapeQueryParameters3D.new()
	var zone := BoxShape3D.new()
	zone.size = Vector3(length+.45,3.8,3.4)
	check.shape = zone
	check.transform = Transform3D(_xf.basis,c+_xf.basis*Vector3(0,1.3,-.93))
	check.collision_mask = 2
	gates.append({"p":Vector2(c.x,c.z),"centre":c,"basis":_xf.basis,"half":length*.5-post,
		"height":height+y.y-y.x, "colour":colour, "check":check, "angle":0.0, "leaves":[]})

func _leaves(door: Dictionary) -> void:
	var saved := body
	var half: float = door.half
	for sign_x: int in [1,-1]:
		var leaf := AnimatableBody3D.new()
		leaf.collision_mask = 0
		leaf.transform = Transform3D(door.basis,door.centre-door.basis.x*(sign_x*half))
		add_child(leaf)
		door.leaves.append(leaf)
		body = leaf
		var x := 0.0 if sign_x>0 else -half
		_gate(x,0,half-.006,door.height,door.colour,false)
		if sign_x<0:
			box(x+.95,.04,0,.048,1.95,.085,door.colour+0x0c0c0c)
			box(x+.80,.97,.046,.09,.14,.06,0xc9b678)
		elif door.colour==0x6b7476:
			box(half-.19,1.5,.06,.16,.24,.03,0xe9e9e2)
		# Overlap by the width of the latch when shut. A ray exactly on
		# the join can otherwise pass between the two bevelled box edges.
		solid(Vector3(half*.5*sign_x,door.height*.5,0),Vector3(half+.05,door.height,.11))
		_commit_merged(leaf)
	body = saved

## the hut in the wall: its gable of the same blocks flush with it, brick under the eaves, tiles and a chimney
func _hut() -> void:
	var y := _span(HUT_A, HUT_B)
	var eave := (y.x + y.y) / 2.0 + TALL + 0.02
	_barn([HUT_A, HUT_B, Vector2(390.84, -361.48), Vector2(387.57, -365.33)], eave, 1.2, "bloque", "tiles")
	var ln := face(HUT_A, HUT_B)
	for s: float in [-1.0, 1.0]:
		bar(Vector3(ln / 2.0 - s * ln / 2.0, eave - 0.06, 0.03), Vector3(ln / 2.0, eave + 1.13, 0.03), 0.07, 0.16, "ladrillo")
	for x: float in [0.2, ln - 0.2]:             # the toothing where it meets the wall
		for k in 5:
			box(x - 0.09, y.y + 0.25 + k * 0.4, 0.0, 0.18, 0.1, 0.02, 0x4c4a45)
	box(ln / 2.0 - 0.27, eave + 0.95, -0.72, 0.54, 1.05, 0.5, "cemento")
	for x: float in [-0.27, 0.17]:
		for z: float in [-0.72, -0.32]:
			box(ln / 2.0 + x, eave + 2.0, z, 0.1, 0.16, 0.1, "ladrillo")
	box(ln / 2.0 - 0.33, eave + 2.16, -0.78, 0.66, 0.06, 0.62, 0x9d968a)
	runs.append([HUT_A, HUT_B])
	home()

func _yard_sheds() -> void:
	# the long one by the track, in two widths, its cream gable over the grey gate; and the one at the top
	_barn([Vector2(409.75, -341.75), Vector2(418.75, -338.63), Vector2(429.4, -369.1), Vector2(420.1, -371.6)], 15.55, 1.45, "crema", "fibro")
	_barn([Vector2(421.7, -368.0), Vector2(429.05, -368.1), Vector2(434.14, -382.68), Vector2(427.71, -384.91)], 15.35, 1.0, "crema", "fibro")
	_barn([Vector2(392.1, -418.87), Vector2(395.5, -430.12), Vector2(426.72, -419.63), Vector2(425.94, -406.3)], 19.2, 1.5, "crema", "fibro")
	# the lean-to behind the grey gate, lower than its wall
	home()
	_walls_under(LEAN_TO, "cemento", func(q: Vector2) -> float: return 13.35 + (q.y + 336.3) * -0.02)
	_hondo_wagon(Vector2(396.7,-381.2),0xe6e4dc,0x89796b,2.1)
	_hondo_wagon(Vector2(401.4,-380),0x526557,0x38443b,1.2)
	home()

func _hondo_wagon(at: Vector2, paint: int, trim: int, tall: float) -> void:
	var y := MapData.normal(at)
	var x := y.cross(Vector3(sin(.28),0,cos(.28))).normalized()
	_xf = Transform3D(Basis(x,y,x.cross(y)),MapData.at(at))
	box(-1.14,.65,-2.5,2.28,.19,5.0,0x524338)
	box(-1.11,.84,-2.46,2.22,tall-.09,4.92,paint)
	for s in [-1,1]:
		for z in [-1.4,-.4]:
			var centre := Vector3(s*1.03,.47,z)
			var frame := _xf
			_xf = frame*Transform3D(Basis(Vector3.FORWARD,s*PI*.5),centre)
			drum(Vector3.DOWN*.15,.47,.47,.32,0x292929,10)
			drum(Vector3.UP*.17,.25,.25,.04,trim,8)
			drum(Vector3.UP*.21,.1,.1,.05,0x433d36,8)
			_xf = frame
		for z in [-2.46,-1.23,0,1.23,2.46]:
			cbox(Vector3(1.12*s,.81+tall*.5,z),Vector3(.058,tall,.084),trim)
		for z in [-2.49,2.49]:
			cbox(Vector3(.54*s,.80+tall*.5,z),Vector3(.98,tall-.21,.06),paint)
		cbox(Vector3(.86*s,.74,2.52),Vector3(.31,.125,.065),0xba2820)
		bar(Vector3(s*.86,.64,-2.45),Vector3(0,.54,-3.65),.11,.1,trim)
	box(-1.16,.75+tall,-2.53,2.32,.09,5.06,trim)
	box(-.06,.02,-3.31,.12,.58,.12,0x584642)
	solid(_xf*Vector3(0,(tall+.84)*.5,0),Vector3(2.34,tall+.84,5.08),.28)

## Walls all round some corners, up to a height that `top` gives for each, and a sheet over them
func _walls_under(p: Array, key, top: Callable, lid = "fibro") -> void:
	pieces += 1
	var mid := Vector2.ZERO
	var lo := INF
	for q: Vector2 in p:
		mid += q / p.size()
		lo = minf(lo, _h(q))
	lo -= 0.45
	for i in p.size():
		var a: Vector2 = p[i]
		var b: Vector2 = p[(i + 1) % p.size()]
		var out := (b - a).orthogonal().normalized()
		if out.dot((a + b) / 2.0 - mid) < 0.0:
			out = -out
		quad(Vector3(a.x, lo, a.y), Vector3(b.x, lo, b.y), Vector3(b.x, top.call(b), b.y), Vector3(a.x, top.call(a), a.y), key, Vector3(out.x, 0, out.y))
	for i in range(1, p.size() - 1):
		var t: Array = []
		for q: Vector2 in [p[0], p[i], p[i + 1]]:
			var o := mid + (q - mid) * 1.035
			t.append(Vector3(o.x, float(top.call(q)) + 0.05, o.y))
		roof(t, lid)

# ---------------- across the road ----------------
## where that paint hangs now: on the side wall of pale blocks, towards the open plot and near the road.
## [the old wall, the middle of the new one, outwards, metres of plain wall]
static func tag_wall() -> Array:
	var d := (PANELS[0] - PANELS_IN).normalized()
	var out := Vector2(-d.y, d.x)
	return [SHUT_TAG, PANELS_IN + d * 8.0 + out * THICK / 2.0, out, 5.0]

func _panels_front() -> void:
	var a: Vector2 = PANELS[0]
	var b: Vector2 = PANELS[1]
	var ln := face(a, b)
	var y := _span(a, b)
	var lo := y.x - 0.45
	var top := y.x + 3.55
	# two bays of concrete panels between steel posts
	for i in 2:
		for k in 5:
			var y0 := lo if k == 0 else y.x + 0.35 + (k - 1) * 0.8
			var y1 := y.x + 0.35 + k * 0.8 - 0.02
			box(0.12 + i * 3.25, y0, -0.12, 3.13, minf(y1, top) - y0, 0.12 + (0.004 if k % 2 else 0.0), [0xb3afa6, 0xaaa69d][k % 2])
	for i in 3:
		box(i * 3.25, lo, -0.1, 0.13, top + 0.04 - lo, 0.15, POST)
	# a gate of old sheet with the sky over it, under a beam
	var g := y.x + 0.25
	_gate(6.7, g, 3.55, 2.65, 0x7a8a99, false)
	for k in 9:                                   # its rust, in drips
		var tall := 0.35 + 0.3 * (k * 5 % 4)
		box(6.86 + k * 0.38, g + 0.08 if k % 3 else g + 2.5 - tall, 0.062, 0.07 + 0.04 * (k % 2), tall, 0.006, 0x85705f)
	box(6.6, top - 0.2, -0.16, 3.8, 0.22, 0.2, 0x5f584e)
	box(8.4, g + 2.65, -0.06, 0.12, top - 0.2 - g - 2.65, 0.1, 0x5f584e)
	# and one of dark red between rendered piers
	for x: float in [10.3, ln - 0.45]:
		box(x, lo, -0.16, 0.45, y.y + 3.05 - lo, 0.2, "cemento")
	box(10.3, y.y + 2.62, -0.155, ln - 10.3, 0.42, 0.19, "cemento")
	_gate(10.75, y.y - 0.35, ln - 11.2, 2.95, 0x6d2f33, false)
	solid(_xf * Vector3(ln / 2.0, (y.x + top) / 2.0, -0.1), Vector3(ln, top - lo, 0.25), _xf.basis.get_euler().y)
	runs.append([a, b])
	# its side to the empty plot, of pale blocks, and the plot's own wall with its brick end
	var side := face(PANELS_IN, a)
	var s := _span(PANELS_IN, a)
	_block_box(0.0, side - 0.02, s.x - 0.45, top - 0.02, THICK, "bloque_claro")
	solid(_xf * Vector3(side / 2.0, (s.x + top) / 2.0, 0.0), Vector3(side, top - s.x + 0.9, THICK), _xf.basis.get_euler().y)
	runs.append([PANELS_IN, a])
	_tapia(PLOT_WALL[0], PLOT_WALL[1], 2.0)
	home()

## the cement shed at the corner of the opening: one slope, whitewash on the side of the opening
func _shed() -> void:
	home()
	_walls_under(SHED, "cemento", func(q: Vector2) -> float: return 17.65 - (372.9 - q.x) * 0.095)
	var ln := face(SHED[2], SHED[1])
	var y := _span(SHED[2], SHED[1])
	for r: Array in [[0.05, 0.2, 1.4, 1.42], [1.4, 0.2, 1.45, 1.5], [2.8, 0.2, ln - 2.86, 1.38]]:     # (the lime, in patches)
		box(r[0], y.x - 0.3, 0.0, r[2], 0.3 + r[3], 0.012 + 0.003 * r[0], 0xd6d0c2)
	box(ln - 1.35, y.y + 1.55, 0.0, 0.5, 0.36, 0.03, 0x2c2e30)
	home()

## the brick warehouse at the end of the opening, with its wide sliding door; its roof of blue-green sheet
func _warehouse() -> void:
	var a: Vector2 = NAVE[0]
	var b: Vector2 = NAVE[1]
	var a2 := a.lerp(NAVE[3], 0.68)
	var b2 := b.lerp(NAVE[2], 0.68)
	_barn([a2, a, b, b2], 17.05, 1.5, "ladrillo", "chapa_verde")
	_barn([b2, a2, NAVE[3], NAVE[2]], 16.2, 0.45, "ladrillo", 0xdedfdb)
	var ln := face(a, b)
	var y := _span(a, b)
	_gate(0.55, y.x + 0.12, 4.9, 3.05, 0xb9bfc0)
	box(0.3, y.x + 3.17, 0.0, 5.5, 0.26, 0.13, ZINC)
	box(0.0, 16.93, 0.0, ln, 0.1, 0.06, 0xd8d3c6)
	home()

# ---------------- poles, lamps, weeds ----------------
func _pole(p: Vector2) -> void:
	home()
	var y := _h(p)
	drum(Vector3(p.x, y - 0.3, p.y), 0.14, 0.1, 7.8, 0x6b5744, 7)
	_xf = Transform3D(Basis(Vector3.UP, 0.86), Vector3(p.x, y, p.y))
	box(-0.05, 7.0, -0.42, 0.1, 0.09, 0.84, 0x6b5744)
	for d: float in [-0.36, 0.36]:
		drum(Vector3(0, 7.09, d), 0.04, 0.03, 0.12, 0xd8d8d0, 6)
	poles.append([_xf * Vector3(0, 7.2, -0.36), _xf * Vector3(0, 7.2, 0.36)])
	home()
	solid(Vector3(p.x, y + 3.6, p.y), Vector3(0.26, 7.6, 0.26))
	feet.append(p)

func _wires() -> void:
	home()
	for i in range(1, poles.size()):
		for d in 2:
			var a: Vector3 = poles[i - 1][d]
			var b: Vector3 = poles[i][d]
			var prev := a
			for k in range(1, 8):
				var t := k / 7.0
				var next := a.lerp(b, t) - Vector3.UP * 2.4 * t * (1.0 - t)
				bar(prev, next, 0.03, 0.03, 0x232326)
				prev = next

func _lamps() -> void:
	for x: float in [343.0, 369.0, 392.5]:
		var best := Vector2.INF
		for q in _kerb(-1, 1.3, 300.0, 430.0).size() - 1:
			var ks := _kerb(-1, 1.3, 300.0, 430.0)
			var a := ks[q]
			var b := ks[q + 1]
			if (a.x - x) * (b.x - x) <= 0.0:
				best = a.lerp(b, (x - a.x) / (b.x - a.x))
		if best == Vector2.INF:
			continue
		var taken := false
		for l: Vector3 in W.lamp_spots:
			taken = taken or Vector2(l.x, l.z).distance_to(best) < 12.0
		for l: Dictionary in W.lamp_bodies:
			taken = taken or Vector2(l["body"].global_position.x, l["body"].global_position.z).distance_to(best) < 12.0
		if not taken:
			_lamp(best)

## a lamp with one arm over the road, on a mast that can be knocked down like the town's
func _lamp(p: Vector2) -> void:
	var to := Vector2.ZERO
	var near := INF
	for q: Array in lane:
		var c := Geometry2D.get_closest_point_to_segment(p, q[0], q[1])
		if c.distance_to(p) < near:
			near = c.distance_to(p)
			to = c - p
	var mast := RigidBody3D.new()
	add_child(mast)
	mast.freeze = true
	mast.mass = 75
	mast.position = MapData.at(p)
	mast.rotation.y = atan2(to.x, to.y)
	var shaft := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = 6.4
	shape.radius = 0.08
	shaft.shape = shape
	shaft.position.y = 3.2
	mast.add_child(shaft)
	home()
	drum(Vector3.ZERO, 0.14, 0.11, 0.45, 0x9a9d9e, 8)
	drum(Vector3.UP * 0.43, 0.075, 0.05, 6.0, 0x9a9d9e, 8)
	bar(Vector3(0, 6.35, 0), Vector3(0, 6.75, 1.0), 0.05, 0.05, 0x9a9d9e)
	cbox(Vector3(0, 6.77, 1.25), Vector3(0.22, 0.11, 0.56), 0x70757a)
	var pane := Parts.part("box", 0xfff2ca, Vector3(0, 6.7, 1.25), Vector3(0.17, 0.035, 0.46))
	mast.add_child(pane)
	_commit_merged(mast)
	# the light is the lamp's head, out on its arm (the user, 24 Dec 2026: «La luz de las farolas no viene de las bombillas»)
	W.lamp_bodies.append({"at": pane.global_position + Vector3.DOWN * 0.1, "body": mast, "glass": [pane], "rad": 0.26})
	masts.append(mast)
	feet.append(p)

func _weeds() -> void:
	home()
	var rng := RandomNumberGenerator.new()
	rng.seed = 641
	for q: Array in [[LOT_TOP, HUT_A, 0.25, 0.9], [HUT_B, LOT_END, 0.25, 0.7], [LOT_END, FRONT_END, 0.3, 0.3], [PANELS[0], PANELS[1], 0.2, 1.4],
			[PLOT_WALL[0], PLOT_WALL[1], 0.3, 0.5], [SHED[1], SHED[0], 0.25, 0.7], [Vector2(389.67, -334.32), Vector2(381.05, -345.16), 0.25, 0.8]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var d := (b - a).normalized()
		var out := Vector2(-d.y, d.x)
		var s := 0.3
		while s < a.distance_to(b):
			_tuft(a + d * s + out * (float(q[2]) + rng.randf() * 0.55), rng.randf_range(0.16, 0.5), rng)
			s += float(q[3]) * rng.randf_range(0.5, 1.6)
	for i in 46:                                   # the green mound before the grey gate, and the plot across the road
		var c := Vector2(410.5, -326.3) if i < 26 else Vector2(368.5, -357.5)
		var r := Vector2(3.6, 1.7) if i < 26 else Vector2(4.6, 4.2)
		var t := rng.randf() * TAU
		var p := c + Vector2(cos(t) * r.x, sin(t) * r.y) * sqrt(rng.randf())
		if MapData.road_edge_dist(p) > 1.2 and (i>=26 or absf(p.x-410.3)>1.65):
			_tuft(p, rng.randf_range(0.25, 0.62), rng)

func _tuft(p: Vector2, tall: float, rng: RandomNumberGenerator) -> void:
	pieces += 1
	var hex: int = [0xa8985a, 0x8b8f4c, 0x6f7f40, 0xb59a58][rng.randi() % 4]
	for i in 4:
		var t := rng.randf() * TAU
		var d := Vector3(cos(t), 0.0, sin(t))
		var w := Vector3(-d.z, 0.0, d.x) * tall * 0.16
		var o := MapData.at(p, 0.01) + d * tall * 0.1
		var tip := o + d * tall * 0.55 + Vector3.UP * tall * rng.randf_range(0.75, 1.1)
		tri(o - w, o + w, tip, hex, (d + Vector3.UP * 0.4).normalized())
		tri(o - w, o + w, tip, hex, (-d + Vector3.UP * 0.4).normalized())
