extends "res://scripts/parcela.gd"
## The petrol station at the south end of the Carretera Antigua, by the Avenida de Martín Descalzo (Catastro 4602002;
## the user, 6 Dec 2026, of these and the Tanatorio: «Pasárselos también»; 7 Dec: «Si, vamos con eso»). By hand, as
## Street View 2024 shows it (Pretil's notes, gasolinera_sur/) and the orthophoto. No brand anywhere: the canopy's
## fascia is plain red.
##   - the row on its west side: the shop (Catastro part 1) with its glass front under the canopy, a little room (part 4)
##     and the back rooms with the toilets (part 3); white render on a grey foot, flat roofs behind a parapet;
##   - the canopy (part 2): a red fascia with a white line at its foot, a white ceiling with its lights, three red
##     columns on one island and two pumps between them. The map's service lane (road 569) runs under its east half:
##     nothing solid stands there;
##   - the self-service car wash south of the row (not in Catastro; the orthophoto, Street View): three bays under
##     orange roofs on blue posts, the coin boxes, a blue portal with «LAVADO»;
##   - the forecourt of concrete round it all.
## The map leaves the parcel to this script once READY says so (tools/bake_godot.py). Each piece is a place of its own.

const READY := true                 # (tools/bake_godot.py: the map leaves the parcel to this script once this says so)
const RC := "4602002VJ5740S"

# the frame of it all: the canopy's north-west corner, along its north edge (x), across it to the south (z)
const O := Vector2(388.95, -1068.89)
const U := Vector2(0.9186, -0.3947)
const CW := 17.56                   # the canopy along x...
const CL := 21.73                   # ...and along z
const FRONT := 2.33                 # where the row's east face stands (x)
# the row, in the frame (Catastro parts 1, 4, 3): the shop, the little room, the back rooms
const SHOP := [Vector2(-3.15, 0.83), Vector2(2.30, 0.83), Vector2(2.32, 13.58), Vector2(-3.77, 13.58)]
const ROOM := [Vector2(-0.11, 13.6), Vector2(2.33, 13.6), Vector2(2.33, 16.06), Vector2(-0.11, 16.06)]
const BACK := [Vector2(-4.22, 16.08), Vector2(2.34, 16.08), Vector2(2.34, 22.94), Vector2(-4.22, 22.94)]
const SHOP_H := 4.0
const ROOM_H := 3.2
const BACK_H := 3.5
const UNDER := 5.2                  # the canopy's ceiling...
const FASCIA := 1.0                 # ...and its fascia over it
const ISLE_X := 6.9                 # the island down the canopy (along z), its columns, its pumps
const COLS := [4.0, 10.9, 17.7]
const PUMPS := [7.45, 14.3]
# the car wash: three bays side by side along z, open to the east (+x)
const WASH_Z := 23.9
const BAY := 3.7
const WASH_X0 := -3.6
const WASH_X1 := 5.6
const POST_H := 3.3
# the forecourt (in the frame)
const YARD := [Vector2(-5.0, -4.0), Vector2(17.8, -4.0), Vector2(17.8, 36.0), Vector2(-5.0, 36.0)]
const LIFT := 0.015

const RED := 0xc8232b
const WHITE := 0xf2f1ec
const BLUE := 0x1f5fb0
const ORANGE := 0xf07a1e
const GREY_FOOT := 0x8e8f8c

var parts_built: Array = []         # (self-test)
var pumps := 0
var columns := 0
var bays := 0
var canopy_tops: Array = []         # [spot, height of its deck over the floor] (self-test)

## builds the station's pieces on the world; [] if the map is not the expected one (not rebaked yet)
static func levantar(world) -> Array:
	if _generic_here():
		push_warning("gasolinera.gd: the map still has Catastro's boxes on the south petrol station (rebake with GASOLINERA_RC)")
		return []
	var out: Array = []
	for k: String in ["fila", "marquesina", "lavado", "suelo"]:
		var s = load("res://scripts/gasolinera.gd").new()
		s.build(world, k)
		out.append(s)
	return out

## whether the map still raises Catastro's own box on the canopy (a roof of the old bake there)
static func _generic_here() -> bool:
	var probe := Vector2(402.08, -1063.65)
	for r in MapData.roofs_flat:
		var pts := PackedVector2Array()
		for i in range(2, r.size(), 2):
			pts.append(Vector2(r[i], r[i + 1]))
		if pts.size() >= 3 and Geometry2D.is_point_in_polygon(probe, pts):
			return true
	return false

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"blanco":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.965, 0.95)), 0.12)
		"techo":            # the canopy's ceiling, lit from the floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.96, 0.94)), 0.3)
		"isla":
			m = Tex.mat("granular_concrete", Color(0.86, 0.85, 0.82))
		"azotea":           # the flat roofs, seen from above
			m = Tex.mat("granular_concrete", Color(0.62, 0.6, 0.57))
		"lona":             # the car wash's orange roofs
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Parts.col(ORANGE)
			lm.roughness = 0.8
			lm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = _glow(lm, 0.15)
		"bloque":           # the grey concrete blocks of the bays' walls
			m = Tex.mat("granular_concrete", Color(0.7, 0.7, 0.68))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, k: String) -> void:
	W = world
	what = k
	name = "Gasolinera_" + k
	var pts: Array = []
	for q: Vector2 in SHOP + BACK:
		pts.append(_w(q))
	_frame(O, U, _mean_ground(pts))
	W.add_child(self)
	match k:
		"fila":
			_tienda()
			_cuartito()
			_trasera()
		"marquesina":
			_marquesina()
		"lavado":
			_lavado()
		"suelo":
			_suelo()
	home()
	_commit()
	parts_built.append(k)
	fits = true

## a spot of the frame on the map (before the frame is set: the constants' own)
static func _w(q: Vector2) -> Vector2:
	return O + U * q.x + Vector2(-U.y, U.x) * q.y

# ---------------- the row: shop, little room, back rooms ----------------
func _tienda() -> void:
	var g := _low(SHOP)
	var nw: Vector2 = SHOP[0]
	var ne: Vector2 = SHOP[1]
	var se: Vector2 = SHOP[2]
	var sw: Vector2 = SHOP[3]
	# the glass front to the canopy (seen from the east its left end is the south one)
	var ln := face(se, ne)
	var door := Rect2(5.2, 0.0, 2.0, 2.45)
	var shops: Array = [Rect2(0.8, 0.45, 3.9, 2.0), Rect2(7.7, 0.45, 4.2, 2.0)]
	var holes: Array = shops.duplicate()
	holes.append(door)
	masonry(0.0, ln, g, SHOP_H, holes, [], "blanco", "blanco")
	_foot(0.0, ln, holes)
	for r: Rect2 in shops:
		box(r.position.x + 0.02, r.position.y + 0.02, -DEEP + 0.01, r.size.x - 0.04, r.size.y - 0.04, 0.03, "vidrio")
		for q: Array in [[r.position.x, r.position.y, 0.06, r.size.y], [r.end.x - 0.06, r.position.y, 0.06, r.size.y], [r.position.x, r.end.y - 0.06, r.size.x, 0.06], [r.position.x, r.position.y, r.size.x, 0.06]]:
			box(q[0], q[1], -DEEP + 0.04, q[2], q[3], 0.06, 0xb7bbbd)
		box((r.position.x + r.end.x) / 2.0 - 0.03, r.position.y, -DEEP + 0.04, 0.06, r.size.y, 0.06, 0xb7bbbd)
	for k in range(2):                       # the sliding doors: two glass leaves in grey frames
		var lx := door.position.x + 0.03 + k * (door.size.x - 0.06) / 2.0
		var lw := (door.size.x - 0.06) / 2.0
		box(lx, 0.02, -DEEP + 0.02, lw, door.size.y - 0.05, 0.03, "vidrio")
		box(lx, 0.02, -DEEP + 0.05, 0.05, door.size.y - 0.05, 0.04, 0xb7bbbd)
		box(lx + lw - 0.05, 0.02, -DEEP + 0.05, 0.05, door.size.y - 0.05, 0.04, 0xb7bbbd)
		box(lx, door.size.y - 0.12, -DEEP + 0.05, lw, 0.08, 0.04, 0xb7bbbd)
	box(door.position.x - 0.1, door.end.y, 0.0, door.size.x + 0.2, 0.35, 0.18, 0x9a9d9f)       # the doors' box
	# the shop's board over the front: white, red letters, a red line under them
	box(3.2, 2.85, 0.0, 6.4, 0.75, 0.06, WHITE)
	box(3.2, 2.88, 0.06, 6.4, 0.08, 0.012, RED)
	_sign("TIENDA", Vector3(6.4, 3.25, 0.075), 80, RED, 0.0062)
	_coping(ln, SHOP_H)                         # the coping
	# its north end (a small window), its back to the west, its south end to the passage
	ln = face(ne, nw)
	var wn := Rect2(2.2, 1.3, 1.0, 0.9)
	masonry(0.0, ln, g, SHOP_H, [wn], [], "blanco", "blanco")
	_foot(0.0, ln, [wn])
	window(wn, 0xd8d8d4, 0x1f2a33, 1)
	grille(wn, 0.12)
	_coping(ln, SHOP_H)
	ln = face(nw, sw)
	masonry(0.0, ln, g, SHOP_H, [], [], "blanco", "blanco")
	_foot(0.0, ln, [])
	box(3.0, 2.2, 0.0, 0.85, 0.55, 0.28, 0xe9e9e4)                    # air units
	box(8.5, 2.2, 0.0, 0.85, 0.55, 0.28, 0xe9e9e4)
	_coping(ln, SHOP_H)
	ln = face(sw, se)                                          # (the little room stands against its east end)
	var bd := Rect2(1.2, 0.0, 0.95, 2.1)
	masonry(0.0, ln, g, SHOP_H, [bd], [], "blanco", "blanco")
	_foot(0.0, ln, [bd])
	_door_leaf(bd, 0x6e7276)
	home()
	_flat_top(SHOP, SHOP_H)
	_prism(SHOP, g, SHOP_H)
	# two red machines and the gas bottles' cage by the front, under the canopy
	for z: float in [9.4, 10.35]:
		box(FRONT + 0.25, 0.0, z, 0.75, 1.85, 0.85, RED)
		box(FRONT + 1.0, 0.95, z + 0.12, 0.012, 0.7, 0.6, 0x1d1f21)
		solid(Vector3(FRONT + 0.625, 0.93, z + 0.425), Vector3(0.75, 1.85, 0.85))
	_jaula(Vector2(FRONT + 0.2, 1.4))
	for q: Vector2 in SHOP:
		feet.append(spot(q.x, q.y))

## a cage of gas bottles against the front: red frame, mesh, the bottles inside
func _jaula(at: Vector2) -> void:
	var w := 1.1
	var d := 0.7
	var h := 1.5
	for q: Vector2 in [Vector2(0, 0), Vector2(w - 0.05, 0), Vector2(0, d - 0.05), Vector2(w - 0.05, d - 0.05)]:
		box(at.x + q.x, 0.0, at.y + q.y, 0.05, h, 0.05, RED)
	box(at.x, h, at.y, w, 0.05, d, RED)
	for k in range(2):
		for j in range(3):
			drum(Vector3(at.x + 0.2 + j * 0.34, 0.02 + k * 0.7, at.y + 0.35), 0.14, 0.14, 0.55, 0x8b9297, 10)
	quad(Vector3(at.x + w + 0.004, 0.05, at.y), Vector3(at.x + w + 0.004, 0.05, at.y + d), Vector3(at.x + w + 0.004, h, at.y + d), Vector3(at.x + w + 0.004, h, at.y), "malla", Vector3(1, 0, 0))
	solid(Vector3(at.x + w / 2.0, h / 2.0, at.y + d / 2.0), Vector3(w, h, d))

## the little room between the shop and the back rooms: a door to the canopy
func _cuartito() -> void:
	var g := _low(ROOM)
	var ln := face(ROOM[2] + Vector2(0.0, -0.025), ROOM[1] + Vector2(0.0, 0.025))
	var dr := Rect2(0.7, 0.0, 0.95, 2.1)
	masonry(0.0, ln, g, ROOM_H, [dr], [], "blanco", "blanco")
	_foot(0.0, ln, [dr])
	_door_leaf(dr, 0x6e7276)
	_coping(ln, ROOM_H)
	ln = face(ROOM[0] + Vector2(0.025, 0.0), ROOM[3] + Vector2(0.025, 0.0))
	masonry(0.0, ln, g, ROOM_H, [], [], "blanco", "blanco")
	_foot(0.0, ln, [])
	home()
	_flat_top([ROOM[0] + Vector2(0.0, 0.025), ROOM[1] + Vector2(0.0, 0.025), ROOM[2] - Vector2(0.0, 0.025), ROOM[3] - Vector2(0.0, 0.025)], ROOM_H)
	# (the shop's wall over its roof, the back rooms' over the passage: what the taller ones show)
	_prism(ROOM, g, ROOM_H)

## the back rooms: the toilets' doors to the canopy, a window to the car wash
func _trasera() -> void:
	var g := _low(BACK)
	var nw: Vector2 = BACK[0]
	var ne: Vector2 = BACK[1]
	var se: Vector2 = BACK[2]
	var sw: Vector2 = BACK[3]
	var ln := face(se, ne)
	var holes: Array = [Rect2(1.0, 0.0, 0.9, 2.1), Rect2(2.6, 0.0, 0.9, 2.1), Rect2(4.6, 1.2, 1.0, 0.9)]
	masonry(0.0, ln, g, BACK_H, holes, [], "blanco", "blanco")
	_foot(0.0, ln, holes)
	_door_leaf(holes[0], 0x2f5fa8)
	_door_leaf(holes[1], 0xa83a3a)
	window(holes[2], 0xd8d8d4, 0x1f2a33, 1)
	grille(holes[2], 0.12)
	box(0.9, 2.35, 0.0, 2.7, 0.32, 0.03, WHITE)
	_sign("ASEOS", Vector3(2.25, 2.51, 0.045), 44, 0x2a2a2a, 0.0048)
	_coping(ln, BACK_H)
	ln = face(sw, se)
	var ws := Rect2(2.5, 1.3, 1.2, 0.9)
	masonry(0.0, ln, g, BACK_H, [ws], [], "blanco", "blanco")
	_foot(0.0, ln, [ws])
	window(ws, 0xd8d8d4, 0x1f2a33, 1)
	grille(ws, 0.12)
	_coping(ln, BACK_H)
	ln = face(nw, sw)
	masonry(0.0, ln, g, BACK_H, [], [], "blanco", "blanco")
	_foot(0.0, ln, [])
	box(2.4, 2.1, 0.0, 0.85, 0.55, 0.28, 0xe9e9e4)
	ln = face(ne, nw)                                          # (the passage's side; the little room stands against the rest)
	masonry(0.0, ln, g, BACK_H, [], [], "blanco", "blanco")
	_foot(0.0, ln, [])
	home()
	_flat_top(BACK, BACK_H)
	_prism(BACK, g, BACK_H)
	for q: Vector2 in BACK:
		feet.append(spot(q.x, q.y))

## the grey foot along a face, cut round the holes that reach it
func _foot(x0: float, x1: float, holes: Array) -> void:
	var cuts: Array = []
	for r: Rect2 in holes:
		if r.position.y < 0.4:
			cuts.append(r)
	cuts.sort_custom(func(p: Rect2, q: Rect2) -> bool: return p.position.x < q.position.x)
	var x := x0
	for r: Rect2 in cuts:
		if r.position.x - x > 0.01:
			plinth(x, r.position.x, 0.4, 0.4, GREY_FOOT, 0.03, -1.5)
		x = maxf(x, r.end.x)
	if x1 - x > 0.01:
		plinth(x, x1, 0.4, 0.4, GREY_FOOT, 0.03, -1.5)

## the coping along the top of a face (each one 4 mm higher than the one before: no two tops on one plane where they meet)
var _cop := 0
func _coping(ln: float, h: float) -> void:
	box(-0.04, h - 0.12 + _cop * 0.004, -0.02, ln + 0.08, 0.14, 0.08, 0xdedcd6)
	_cop += 1

## a flat roof inside its walls a little under their coping
func _flat_top(pts: Array, h: float) -> void:
	var p := PackedVector2Array()
	for q: Vector2 in pts:
		p.append(q)
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	flat(p, h - 0.25, "azotea")

# ---------------- the canopy ----------------
func _marquesina() -> void:
	var x0 := FRONT - 0.55               # (its west edge over the shop's coping)
	var lx := CW - x0
	var lz := CL
	var top := UNDER + FASCIA
	# the red fascia round it, a white line at its foot (a centimetre proud), the ceiling, the deck
	box(x0, UNDER, 0.0, lx, FASCIA, 0.12, RED)
	box(x0, UNDER, lz - 0.12, lx, FASCIA, 0.12, RED)
	box(x0, UNDER, 0.12, 0.12, FASCIA, lz - 0.24, RED)
	box(CW - 0.12, UNDER, 0.12, 0.12, FASCIA, lz - 0.24, RED)
	box(x0 - 0.01, UNDER + 0.06, -0.01, lx + 0.02, 0.1, 0.012, WHITE)
	box(x0 - 0.01, UNDER + 0.06, lz - 0.002, lx + 0.02, 0.1, 0.012, WHITE)
	box(x0 - 0.01, UNDER + 0.06, 0.12, 0.012, 0.1, lz - 0.24, WHITE)
	box(CW - 0.002, UNDER + 0.06, 0.12, 0.012, 0.1, lz - 0.24, WHITE)
	# the name on the fascia, in white, on its three free sides (the user, 8 Dec: «La Llana», as its cafe-bar)
	for pr: Array in [[Vector2(CW, lz), Vector2(CW, 0.0)], [Vector2(CW, 0.0), Vector2(x0, 0.0)], [Vector2(x0, lz), Vector2(CW, lz)]]:
		var fl := face(pr[0], pr[1])
		_sign("LA LLANA", Vector3(fl / 2.0, UNDER + 0.6, 0.02), 90, 0xffffff, 0.0068)
	home()
	quad(Vector3(x0 + 0.12, UNDER + 0.05, 0.12), Vector3(CW - 0.12, UNDER + 0.05, 0.12), Vector3(CW - 0.12, UNDER + 0.05, lz - 0.12), Vector3(x0 + 0.12, UNDER + 0.05, lz - 0.12), "techo", Vector3.DOWN)
	quad(Vector3(x0 + 0.12, top - 0.2, 0.12), Vector3(x0 + 0.12, top - 0.2, lz - 0.12), Vector3(CW - 0.12, top - 0.2, lz - 0.12), Vector3(CW - 0.12, top - 0.2, 0.12), 0x9fa3a5, Vector3.UP)
	var nx := int(lx / 3.2)
	var nz := int(lz / 3.2)
	for i in range(nx):
		for j in range(nz):
			var cx := x0 + lx * (i + 0.5) / nx
			var cz := lz * (j + 0.5) / nz
			quad(Vector3(cx - 0.3, UNDER + 0.04, cz - 0.3), Vector3(cx + 0.3, UNDER + 0.04, cz - 0.3), Vector3(cx + 0.3, UNDER + 0.04, cz + 0.3), Vector3(cx - 0.3, UNDER + 0.04, cz + 0.3), "foco", Vector3.DOWN)
	solid(Vector3(x0 + lx / 2.0, UNDER + FASCIA / 2.0, lz / 2.0), Vector3(lx, FASCIA, lz))
	canopy_tops.append([spot(x0 + lx / 2.0, lz / 2.0), top])
	# the island down it (along z), in a frame of its own: x along the island, z across it (to the west)
	var z0 := float(COLS[0]) - 1.6
	var z1 := float(COLS[COLS.size() - 1]) + 1.6
	var g := _low([Vector2(ISLE_X - 0.65, z0), Vector2(ISLE_X + 0.65, z0), Vector2(ISLE_X - 0.65, z1), Vector2(ISLE_X + 0.65, z1)])
	var ih := 0.17
	face(Vector2(ISLE_X, 0.0), Vector2(ISLE_X, 1.0))
	box(z0 + 0.4, g, -0.65, z1 - z0 - 0.8, ih - g, 1.3, "isla")
	box(z0, g, -0.65, 0.4, ih - g, 1.3, 0xe2b81f)
	box(z1 - 0.4, g, -0.65, 0.4, ih - g, 1.3, 0xe2b81f)
	for cz: float in COLS:
		box(cz - 0.26, ih + 0.45, -0.26, 0.52, UNDER + 0.05 - ih - 0.45, 0.52, RED)
		box(cz - 0.3, ih, -0.3, 0.6, 0.45, 0.6, 0xd9dcde)                 # (its grey foot)
		columns += 1
	for pz: float in PUMPS:
		_surtidor(pz, ih)
	drum(Vector3(z0 + 0.6, ih, 0.0), 0.2, 0.22, 0.75, 0x3d5d3a, 10)          # a bin at each end
	drum(Vector3(z1 - 0.6, ih, 0.0), 0.2, 0.22, 0.75, 0x3d5d3a, 10)
	home()
	solid(Vector3(ISLE_X, (g + ih) / 2.0, (z0 + z1) / 2.0), Vector3(1.3, ih - g, z1 - z0))
	for cz: float in COLS:
		solid(Vector3(ISLE_X, (ih + UNDER) / 2.0, cz), Vector3(0.52, UNDER - ih, 0.52))
		feet.append(spot(ISLE_X, cz))
	for pz: float in PUMPS:
		solid(Vector3(ISLE_X, ih + 1.06, pz), Vector3(0.56, 2.12, 1.1))
		feet.append(spot(ISLE_X, pz))
	for q: Vector2 in [Vector2(ISLE_X - 0.65, z0), Vector2(ISLE_X + 0.65, z1)]:
		feet.append(spot(q.x, q.y))
	# the air and water post by the canopy's south-east corner
	box(FRONT + 2.2, 0.0, CL - 1.2, 0.4, 1.4, 0.3, 0x2a63b5)
	box(FRONT + 2.24, 1.0, CL - 1.212, 0.32, 0.25, 0.012, 0xe8e8e4)
	solid(Vector3(FRONT + 2.4, 0.7, CL - 1.05), Vector3(0.4, 1.4, 0.3))

## a pump on the island (in the island's frame: x along it, z across), its two faces across it
func _surtidor(cx: float, y0: float) -> void:
	var w := 1.1
	var dd := 0.56
	var xa := cx - w / 2.0
	box(xa, y0, -dd / 2.0, w, 0.55, dd, RED)
	box(xa + 0.02, y0 + 0.55, -dd / 2.0 + 0.02, w - 0.04, 1.25, dd - 0.04, 0xd5d8da)
	box(xa, y0 + 1.8, -dd / 2.0, w, 0.32, dd, RED)
	for s: float in [-1.0, 1.0]:
		var zf := s * (dd / 2.0 - 0.02 + 0.006)
		var n := Vector3(0, 0, s)
		for r: Array in [[y0 + 1.32, y0 + 1.62, "pantalla"], [y0 + 0.95, y0 + 1.22, 0x1d1f21]]:
			var ya: float = r[0]
			var yb: float = r[1]
			if s > 0.0:
				quad(Vector3(xa + 0.22, ya, zf), Vector3(xa + w - 0.22, ya, zf), Vector3(xa + w - 0.22, yb, zf), Vector3(xa + 0.22, yb, zf), r[2], n)
			else:
				quad(Vector3(xa + w - 0.22, ya, zf), Vector3(xa + 0.22, ya, zf), Vector3(xa + 0.22, yb, zf), Vector3(xa + w - 0.22, yb, zf), r[2], n)
		for k in range(2):
			var hx := xa + 0.25 + k * 0.6
			var hz := s * (dd / 2.0 + 0.04)
			box(hx - 0.06, y0 + 0.95, hz - 0.05, 0.12, 0.22, 0.1, 0x2a2a2a if k == 0 else 0x1f7a3a)
			bar(Vector3(hx, y0 + 2.0, s * 0.2), Vector3(hx + 0.05, y0 + 0.75, hz + s * 0.18), 0.035, 0.035, 0x161616)
			bar(Vector3(hx + 0.05, y0 + 0.75, hz + s * 0.18), Vector3(hx, y0 + 1.05, hz), 0.035, 0.035, 0x161616)
	pumps += 1

# ---------------- the car wash ----------------
func _lavado() -> void:
	var x0 := WASH_X0
	var x1 := WASH_X1
	var z_end := WASH_Z + 3.0 * BAY
	var g := _low([Vector2(x0, WASH_Z), Vector2(x1, WASH_Z), Vector2(x0, z_end), Vector2(x1, z_end)])
	var pad_y := 0.05
	# the bays' floor (concrete, a drain down each) and the back wall of grey blocks
	box(x0, g, WASH_Z, x1 - x0 + 0.6, pad_y - g, z_end - WASH_Z, "isla")
	box(x0 - 0.25, g, WASH_Z - 0.1, 0.25, 2.2 - g, z_end - WASH_Z + 0.2, "bloque")
	solid(Vector3(x0 - 0.125, (g + 2.2) / 2.0, (WASH_Z + z_end) / 2.0), Vector3(0.25, 2.2 - g, z_end - WASH_Z + 0.2))
	for i in range(4):                       # the walls between the bays (the ends too), low at the front
		var z := WASH_Z + i * BAY
		box(x0, pad_y, z - 0.1, 5.0, 2.2 - pad_y, 0.2, "bloque")
		box(x0 + 5.0, pad_y, z - 0.1, 2.5, 1.1 - pad_y, 0.2, "bloque")
		solid(Vector3(x0 + 3.75, 1.1, z), Vector3(7.5, 2.2, 0.2))
	for i in range(3):
		var zm := WASH_Z + (i + 0.5) * BAY
		box(x0 + 1.0, pad_y, zm - 0.15, x1 - x0 - 1.4, 0.006, 0.3, 0x3a3c3e)
		# the coin box against the wall at its mouth, its hose on a boom
		var zb := WASH_Z + i * BAY + 0.12
		box(x0 + 7.6, pad_y, zb, 0.55, 1.55, 0.42, 0x2a63b5)
		box(x0 + 7.62, pad_y + 0.9, zb + 0.42, 0.5, 0.45, 0.012, 0xe8e8e4)
		box(x0 + 7.75, pad_y + 0.55, zb + 0.42, 0.25, 0.25, 0.012, RED)
		solid(Vector3(x0 + 7.875, 0.8, zb + 0.21), Vector3(0.55, 1.55, 0.42))
		bar(Vector3(x0 + 2.0, POST_H - 0.3, zm), Vector3(x0 + 6.0, POST_H - 0.3, zm), 0.08, 0.08, 0xb9bcbe)
		bays += 1
	# the posts and the orange roofs, one over each bay (a low ridge down its middle)
	for i in range(4):
		var z := WASH_Z + i * BAY
		for x: float in [x0 + 0.2, x1 - 0.2]:
			box(x - 0.11, g, z - 0.11, 0.22, POST_H - g, 0.22, BLUE)      # (a centimetre proud of the wall it stands in)
			solid(Vector3(x, (g + POST_H) / 2.0, z), Vector3(0.2, POST_H - g, 0.2))
			feet.append(spot(x, z))
		bar(Vector3(x0 + 0.1, POST_H, z), Vector3(x1 - 0.1, POST_H, z), 0.16, 0.16, BLUE)
	for i in range(3):
		var za := WASH_Z + i * BAY - 0.15
		var zb := WASH_Z + (i + 1) * BAY + 0.15
		var zm := (za + zb) / 2.0
		var rise := 0.9
		var a := Vector3(x0 - 0.2, POST_H + 0.1, za)
		var b := Vector3(x1 + 0.3, POST_H + 0.1, za)
		var c := Vector3(x1 + 0.3, POST_H + 0.1, zb)
		var d := Vector3(x0 - 0.2, POST_H + 0.1, zb)
		var t0 := Vector3(x0 + 1.3, POST_H + 0.1 + rise, zm)
		var t1 := Vector3(x1 - 1.2, POST_H + 0.1 + rise, zm)
		roof([a, b, t1, t0], "lona")
		roof([c, d, t0, t1], "lona")
		roof([d, a, t0], "lona")
		roof([b, c, t1], "lona")
	# the blue portal at the bays' mouths, «LAVADO» on it to the road
	var px := x1 + 0.35
	box(px, g, WASH_Z - 0.35, 0.25, POST_H + 0.6 - g, 0.25, BLUE)
	box(px, g, z_end + 0.1, 0.25, POST_H + 0.6 - g, 0.25, BLUE)
	solid(Vector3(px + 0.125, (g + POST_H + 0.6) / 2.0, WASH_Z - 0.225), Vector3(0.25, POST_H + 0.6 - g, 0.25))
	solid(Vector3(px + 0.125, (g + POST_H + 0.6) / 2.0, z_end + 0.225), Vector3(0.25, POST_H + 0.6 - g, 0.25))
	face(Vector2(px + 0.25, z_end + 0.35), Vector2(px + 0.25, WASH_Z - 0.35))
	var ln := z_end - WASH_Z + 0.7
	box(0.0, POST_H + 0.6, -0.25, ln, 0.7, 0.25, BLUE)
	box(0.3, POST_H + 0.68, 0.0, ln - 0.6, 0.54, 0.012, WHITE)
	_sign("LAVADO", Vector3(ln / 2.0, POST_H + 0.95, 0.026), 88, BLUE, 0.0064)
	home()
	feet.append(spot(px, WASH_Z - 0.35))
	feet.append(spot(px, z_end + 0.1))

# ---------------- the forecourt ----------------
func _suelo() -> void:
	var cutters: Array = _caps(_w(Vector2(8.0, 15.0)), 90.0)
	var world_pts: Array = []
	for q: Vector2 in YARD:
		world_pts.append(_w(q))
	for p: PackedVector2Array in _minus([ccw(world_pts)], cutters):
		paved += _lay_map(p, LIFT, "hormigon")
		_no_furniture(p)

## Where a car stops to fill its tank at this station's pumps (Sistemas's tank, 0.4.3; the user, 8 Dec 2026: «un cilindro
## de objetivo... más pequeño y al lado de los surtidores»): one {"p": the stopped car's middle on the map, beside an
## island, "key": the precios.gd key of the station's unleaded 95} per island. Only the piece that built the pumps
## answers; the others give none. Sistemas's props.gd puts the small cylinder there.
func surtidores() -> Array:
	if not parts_built.has("marquesina") or pumps == 0:
		return []
	var out: Array = []
	for pz: float in PUMPS:                                          # (west of the island, off the service lane that runs east of it)
		out.append({"p": _w(Vector2(ISLE_X - 0.65 - 1.25, pz)), "key": "llana_sp95"})
	return out

## Keep the pump providers in scene order across arrivals and changes of town.
func _enter_tree() -> void:
	if not is_in_group(&"matritellus_fuel_stations"):
		add_to_group(&"matritellus_fuel_stations")
