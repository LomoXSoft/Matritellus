extends "res://scripts/obra.gd"
## The brick block of the Calle de Ramón y Cajal over the west mouth of the Paseo de Sancho Álvarez (the user, 14 December
## 2026: "Se podría hacer el pasaje sancho álvarez? Ahora mismo quitando las entradas está un poco en bruto", a red circle
## round this mouth with its garage ramp, and "Trazado real ... habrá que inventar un poco"), built by hand on the house
## `cajal_5` of the map.
##
## The map has the house in two pieces, north and south of the Paseo (Texturas's "paso" cut of 14 Dec): this builds both
## and the three floors of brick that bridge the gap between them, as real_paso.gd does at the other end. The game's
## ground climbs some 1.5 m under the block (its relief is 2.5 times the real one), so the passage's ceiling climbs
## with it: level floors above, a sloping soffit below, the same headroom all the way through.
##
## Under it (Street View, November 2024): a walk along the north wall, the garage's ramp down the middle between iron
## railings on low white walls, a narrow strip along the south wall with a pink-framed shop window. The game's ground
## cannot be dug this near a street, so the ramp does not go down: its floor darkens to black between the railings
## (sancho_suelo.gd lays it, and the red and cream squares of the walk) and nobody walks on to it.
##
## On the street (Street View, November 2024), north to south: a greengrocer under a yellow awning, the flats' door in
## a stone surround, the pastry shop (a green board in script, the green box of its awning with MAZAPANES on it, two
## beige shutters), the mouth, the Paseo's name on a plate, a pink-framed window and a door with an iron grille. Above,
## a band of brick standing out over the white ground floor with the cables along it, and three floors of red brick:
## balconies set in behind their parapets with short white railings and green awnings, windows with white blinds, a
## glazed gallery over the mouth. The shops carry no name of their own yet (the user's to give).
## Still to come: the roof, the back on the Paseo. No characters. No lights. Nothing is entered.

const HOUSE := "cajal_5"
const MOUTH := [Vector2(-154.04, 44.14), Vector2(-135.70, 46.22), Vector2(-136.05, 52.28), Vector2(-154.89, 50.15)]      # the passage's corners on the map: the north pier on the street, north at the back, south at the back, the south pier
const TOP := 12.6                         # the eaves, over the street at the mouth (the map's h)
const GF := 3.5                           # the first floor's foot
const SOF := 3.05                         # the passage's ceiling at the street...
const CLEAR := 2.95                       # ...and how far over the ground it is at the back, where the Paseo has climbed
const ROOM := 2.8                         # the least headroom anywhere under it
const INSET := 0.025                      # how far inside the map's line the kit stands a wall (ring_walls)
const ANDEN := 2.7                        # the north walk: from the wall to the ramp's kerb (neighbours walk 0.9 m either side of the Paseo's line, 0.38 m wide each way: game.gd _walker_plan)
const RAMPA := 5.05                       # the far side of the ramp's south kerb: a metre of walk is left along the south wall, to its shop window
const KERB_W := 0.1
const R0 := 1.0                           # where the ramp's railings begin, from the street...
const R1 := 7.5                           # ...and where it goes under the floor
const ROOF_RISE := 2.6                      # the roof's point over its eaves
const KERB := 0.28                        # its low walls
const RAIL := 1.05                        # the top of its railings
const FLOORS := [3.5, 6.55, 9.6]           # the feet of the three floors of brick
const TERRAZA := 0x8f8a80
const WHITE := 0xeeece6
const BLIND := 0xe9e4d2
const BLIND_D := 0xcfcabb
const SILL_C := 0xcfc8ba
const CABLE := 0x1c1c1e
const SHUTTER_B := 0xd9caa2                # the pastry shop's shutters
const SHUTTER_D := 0xbfae84
const SHOP_G := 0x1d6a4b                   # its green
const AWN_Y := 0xe3b62f                    # the greengrocer's awning
const AWN_G := 0x2f7a4a                    # the balconies' awnings
const FRUIT := [0xe08a1e, 0xb8322a, 0x6d9a3a, 0xe3c53a, 0x7a3a6a, 0xd9642a]
const PINK := 0xdcae9f
const GLASS := 0x1f2a33
const ALU := 0x9a9c9e

var fits := false                         # the map still has the house in two pieces with the passage's four corners
var from_map := 0                         # how many of the four corners were read from the map
var long := 0.0                           # the front on the street
var outlines: Array = []                  # the two pieces, in this frame
var corners: Array = []                   # the passage's four corners, in this frame
var sof_back := 0.0                       # the ceiling at the back, over the floor
var headroom := 99.0                      # the least height under the ceiling
var mouth: Vector2                        # on the street before the north walk, on the map...
var through: Vector2                      # ...and on the Paseo behind the block
var walls := 0                            # the plain walls of the two pieces
var notch: Array = []                     # the light well Catastro has on the passage's north side: walled off, solid
var bodies := 0                           # its solid bodies...
var by_triangles := 0                     # ...and the outlines Godot could not split into convex parts (made of their triangles)
var paso_l := 0.0                         # the passage: how long its north wall is...
var paso_w := 0.0                         # ...and how wide it is
var rails := 0                            # the stretches of railing round the ramp
var back_windows := 0                      # the windows of its back, over the way out to the Paseo
var roof_faces := 0                        # the slopes of its roof of tile
var fronts := 0                           # the stretches of front on the street built with their openings (the bridge's is another)
var windows := 0                          # the windows of the three floors
var terraces := 0                         # their balconies
var galleries := 0                        # the glazed galleries over the mouth
var shutters := 0                         # the pastry shop's
var awnings: Array = []                   # [one end of its outer edge, the other (on the map), how high its lowest edge is, in the world] of the greengrocer's
var door_feet: Array = []                 # how far each door's foot is over the street before it
var _pa: Vector2                          # the north pier's corner, in this frame
var _ul: Vector2                          # along the passage, from the street in
var _us: Vector2                          # across it, north to south

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the white render of the ground floor on the street
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95)), 0.3)
		"paso":             # the same under the block, in its shade: the passage's walls and ceiling, the ramp's low walls
			m = Tex.mat("painted_plaster_wall", Color(0.9, 0.885, 0.85))
		"ladrillo", "ladrillo_o":         # the red brick of the three floors; darker, its bands and courses
			var k := 1.0 if String(key) == "ladrillo" else 0.8
			var picked: String = Tex.pick("brick_red")
			if picked != "":
				var tinted: bool = bool(Tex.info(picked.get_slice("@", 0))["tint"])
				m = Tex.mat(picked, Color(0.86 * k, 0.6 * k, 0.5 * k) if tinted else Color(k, k, k))
			else:
				m = Tex.mat("medieval_red_brick", Color(k, k, k))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var o := Vector2(float(hd["o"][0]), float(hd["o"][1]))
	var u := Vector2(float(hd["u"][0]), float(hd["u"][1])).normalized()
	var out := Vector2(-u.y, u.x)
	long = float(hd["len"])
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(o.x, 0.0, o.y))
	level = MapData.height(((MOUTH[0] as Vector2) + (MOUTH[3] as Vector2)) / 2.0 + out * 0.6) + 0.02      # the floor: the street before the mouth
	transform.origin.y = level
	W.add_child(self)
	var found: Array = MOUTH.duplicate()
	var near: Array = [0.6, 0.6, 0.6, 0.6]
	var hit: Array = [false, false, false, false]
	for pc: Dictionary in hd["pieces"]:
		var raw: Array = pc["ring"]
		var line: Array = []
		for i in range(0, raw.size(), 2):
			var p := Vector2(float(raw[i]), float(raw[i + 1]))
			line.append(_here(p))
			for k in range(4):
				var gap: float = p.distance_to(MOUTH[k])
				if gap < float(near[k]):
					near[k] = gap
					found[k] = p
					hit[k] = true
		outlines.append(line)
	for k in range(4):
		corners.append(_here(found[k]))
		if bool(hit[k]):
			from_map += 1
	fits = from_map == 4 and outlines.size() == 2
	var a: Vector2 = corners[0]
	var b: Vector2 = corners[1]
	var c: Vector2 = corners[2]
	var d: Vector2 = corners[3]
	_pa = a
	_ul = (b - a).normalized()
	_us = Vector2(-_ul.y, _ul.x)
	if (d - a).dot(_us) < 0.0:
		_us = -_us
	paso_l = a.distance_to(b)
	paso_w = (d - a).dot(_us)
	# the ceiling: level with the street's at the mouth, as high over the ground at the back, and nowhere lower than ROOM
	var back := -99.0
	for s: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var q: Vector2 = b.lerp(c, s)
		back = maxf(back, ground(q.x, q.y + 0.2))
	sof_back = maxf(SOF, back + CLEAR)
	for i in range(1, 13):
		var t: float = i / 12.0
		for s: float in [0.04, 0.5, 0.96]:
			var q: Vector2 = a.lerp(b, t).lerp(d.lerp(c, t), s)
			sof_back = maxf(sof_back, SOF + (ground(q.x, q.y) + ROOM - SOF) / t)
	for i in range(13):
		var t: float = i / 12.0
		for s: float in [0.04, 0.5, 0.96]:
			var q: Vector2 = a.lerp(b, t).lerp(d.lerp(c, t), s)
			headroom = minf(headroom, lerpf(SOF, sof_back, t) - ground(q.x, q.y))
	# the two pieces: plain walls all round, but for their sides on the passage
	var chain: Array = []
	var street: Array = []
	var eaves: Array = []                                # every outer wall's top: the roof starts at them
	for line: Array in outlines:
		var skip: Array = []
		var n := line.size()
		for i in range(n):
			var p: Vector2 = line[i]
			var q: Vector2 = line[(i + 1) % n]
			var inner: bool = (_off(p, a, b) < 1.6 and _off(q, a, b) < 1.6) or (_off(p, d, c) < 0.4 and _off(q, d, c) < 0.4)
			if not inner:
				eaves.append([p, q])
			if inner:
				skip.append(i)
			elif p.y > -0.6 and q.y > -0.6 and p.distance_to(q) > 2.0:      # (its side on the street: built below with its openings)
				skip.append(i)
				street.append([p, q] if p.x < q.x else [q, p])
		ring_walls(line, -2.0, GF, "revoco", skip)
		ring_walls(line, GF, TOP - 0.02, "ladrillo", skip)
		walls += n - skip.size()
		flat(PackedVector2Array(line), TOP - 0.02, TERRAZA)
		_macizo(PackedVector2Array(line), -2.0, TOP)
		for i in range(n):                               # (the points of the north piece along the passage's line: Catastro's light well stands back from it)
			var p: Vector2 = line[i]
			if _off(p, a, b) < 1.6 and p.distance_to(a) > 0.3 and p.distance_to(b) > 0.3:
				chain.append(p)
	home()
	for run: Array in street:
		var fln: float = _frente(run[0], run[1])
		if (run[0] as Vector2).x < 1.0:
			_bajo_norte(fln)
			_alto(fln, [["t", 0.9, 2.6], ["v", 4.6, 1.4], ["v", 7.3, 1.4], ["t", 9.8, 2.6]])
		else:
			_bajo_sur(fln)
			_alto(fln, [["v", 1.15, 1.4]])
		fronts += 1
		home()
	# the passage and the bridge over it, each wall as far inside the map's line as the kit stands the others
	var out_f := Vector2(-(d - a).normalized().y, (d - a).normalized().x)      # out of the front, to the street
	var out_b := Vector2(-(b - c).normalized().y, (b - c).normalized().x)      # out of the back, to the Paseo
	var a2: Vector2 = a - _us * INSET - out_f * INSET
	var d2: Vector2 = d + _us * INSET - out_f * INSET
	var b2: Vector2 = b - _us * INSET - out_b * INSET
	var c2: Vector2 = c + _us * INSET - out_b * INSET
	var ln := face(a2, b2)                               # its north wall
	pieces += 1
	quad(Vector3(0, -2.0, 0), Vector3(ln, -2.0, 0), Vector3(ln, sof_back, 0), Vector3(0, SOF, 0), "paso", Vector3(0, 0, 1))
	home()
	_pared_sur(c2, d2)
	pieces += 1
	tri(Vector3(a2.x, SOF, a2.y), Vector3(b2.x, sof_back, b2.y), Vector3(c2.x, sof_back, c2.y), "paso", Vector3.DOWN)
	tri(Vector3(a2.x, SOF, a2.y), Vector3(c2.x, sof_back, c2.y), Vector3(d2.x, SOF, d2.y), "paso", Vector3.DOWN)
	# the bridge: its face on the street, its face on the Paseo, its top
	var fl := face(a2, d2)
	pieces += 1
	quad(Vector3(0, SOF, 0), Vector3(fl, SOF, 0), Vector3(fl, GF, 0), Vector3(0, GF, 0), "revoco", Vector3(0, 0, 1))
	_alto(fl, [["g", 1.0, fl - 2.0]])
	var bl := face(c2, b2)
	pieces += 1
	var backs: Array = []                                # its windows over the way out: two a floor
	for wy: float in [maxf(sof_back + 0.5, 5.05), 7.6, 10.65]:
		for wx: float in [0.9, bl - 2.3]:
			backs.append(Rect2(wx, wy, 1.4, 1.25))
	masonry(0.0, bl, sof_back, TOP - 0.02, backs, [], "ladrillo", "ladrillo")
	box(0.0, TOP - 0.3, 0.0, bl, 0.1, 0.06, "ladrillo_o")
	box(0.0, TOP - 0.2, 0.0, bl, 0.26, 0.14, "ladrillo_o")
	for k in range(backs.size()):
		_ventana(backs[k], [0.3, 0.0, 0.7, 0.15, 1.0, 0.4][k % 6])
		back_windows += 1
	home()
	flat(PackedVector2Array([a, b, c, d]), TOP - 0.02, TERRAZA)
	# the roof: of tile, its slopes rising from the top of every outer wall to one point over the middle (the aerial
	# photograph shows its hips meeting by the light well); the flat tops stay under it
	eaves.append([a, d])
	eaves.append([b, c])
	var r_lo := Vector2(99999.0, 99999.0)
	var r_hi := Vector2(-99999.0, -99999.0)
	for run: Array in eaves:
		for q: Vector2 in run:
			r_lo = Vector2(minf(r_lo.x, q.x), minf(r_lo.y, q.y))
			r_hi = Vector2(maxf(r_hi.x, q.x), maxf(r_hi.y, q.y))
	var peak := Vector3((r_lo.x + r_hi.x) / 2.0, TOP + ROOF_RISE, (r_lo.y + r_hi.y) / 2.0)
	for run: Array in eaves:
		var p: Vector2 = run[0]
		var q: Vector2 = run[1]
		if p.distance_to(q) < 0.05:
			continue
		roof([Vector3(p.x, TOP, p.y), Vector3(q.x, TOP, q.y), peak])
		roof_faces += 1
	_hull([Vector3(a.x, SOF + 0.05, a.y), Vector3(d.x, SOF + 0.05, d.y), Vector3(b.x, sof_back + 0.05, b.y), Vector3(c.x, sof_back + 0.05, c.y),
		Vector3(a.x, TOP, a.y), Vector3(d.x, TOP, d.y), Vector3(b.x, TOP, b.y), Vector3(c.x, TOP, c.y)])      # (over the passage only above its ceiling: the camera behind you comes in under it)
	var well_in := 0.0
	for p: Vector2 in chain:
		well_in = maxf(well_in, _off(p, a, b))
	if chain.size() >= 3 and well_in > 0.3:              # the light well: behind the passage's wall, roofed, solid
		notch = chain
		var well := PackedVector2Array(chain)
		flat(well, TOP - 0.02, TERRAZA)
		_macizo(well, -2.0, TOP)
	_rampa()
	_commit()
	var m: Vector2 = _pp(-1.6, ANDEN / 2.0)
	mouth = spot(m.x, m.y)
	var e: Vector2 = _pp(paso_l + 2.0, paso_w / 2.0)
	through = spot(e.x, e.y)

## The passage's south wall, from its back end to the street: white, a shop window framed in pink near the mouth
func _pared_sur(c2: Vector2, d2: Vector2) -> void:
	var ln := face(c2, d2)
	var q: Vector2 = _pp(2.85, paso_w - 0.3)
	var foot: float = ground(q.x, q.y)
	var win := Rect2(ln - 4.2, foot + 0.85, 2.7, 1.6)
	masonry(0.0, ln, -2.0, SOF, [win], [], "paso", "paso")
	pieces += 1
	tri(Vector3(0, SOF, 0), Vector3(ln, SOF, 0), Vector3(0, sof_back, 0), "paso", Vector3(0, 0, 1))
	var fw := 0.14
	box(win.position.x - fw, win.position.y - fw, 0.0, fw, win.size.y + 2.0 * fw, 0.03, PINK)
	box(win.end.x, win.position.y - fw, 0.0, fw, win.size.y + 2.0 * fw, 0.03, PINK)
	box(win.position.x, win.end.y, 0.0, win.size.x, fw, 0.03, PINK)
	box(win.position.x, win.position.y - fw, 0.0, win.size.x, fw, 0.03, PINK)
	var x0 := win.position.x + 0.012
	var w := win.size.x - 0.024
	var y0 := win.position.y + 0.012
	var h := win.size.y - 0.024
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for r: Array in [[x0, y0, 0.05, h], [x0 + w - 0.05, y0, 0.05, h], [x0 + 0.05, y0 + h - 0.05, w - 0.1, 0.05], [x0 + 0.05, y0, w - 0.1, 0.05]]:
		box(float(r[0]), float(r[1]), -0.265, float(r[2]), float(r[3]), 0.04, ALU)
	home()

## The garage's ramp between its railings: a low white wall and an iron railing along each side and across its far
## end, where it goes under the floor. Its floor is sancho_suelo.gd's. Nobody walks on to it.
func _rampa() -> void:
	var n0: float = ANDEN + KERB_W / 2.0
	var s0: float = RAMPA - KERB_W / 2.0
	_baranda(R0, n0, R1, n0)
	_baranda(R0, s0, R1, s0)
	_baranda(R1, n0, R1, s0)
	_tope(R0, n0, R1, n0)
	_tope(R0, s0, R1, s0)
	_tope(R1, n0, R1, s0)
	_tope(R0 + 0.25, n0, R0 + 0.25, s0, 2.2)             # (and across its mouth, unseen: there is no going down it)

## a stretch of low wall with its railing, from one spot of the passage (along, across) to another, on the ground
func _baranda(l0: float, s0: float, l1: float, s1: float) -> void:
	var run := Vector2(l1 - l0, s1 - s0).length()
	var n := maxi(1, int(ceil(run / 1.3)))
	for i in range(n):
		var f0: float = float(i) / n
		var f1: float = float(i + 1) / n
		var p: Vector3 = _p3(lerpf(l0, l1, f0), lerpf(s0, s1, f0))
		var q: Vector3 = _p3(lerpf(l0, l1, f1), lerpf(s0, s1, f1))
		bar(p + Vector3.UP * (KERB / 2.0 - 0.15), q + Vector3.UP * (KERB / 2.0 - 0.15), KERB_W, KERB + 0.3, "paso")
		bar(p + Vector3.UP * (KERB + 0.06), q + Vector3.UP * (KERB + 0.06), 0.03, 0.03, IRON)
		bar(p + Vector3.UP * RAIL, q + Vector3.UP * RAIL, 0.045, 0.04, IRON)
		var m := maxi(1, int(round(p.distance_to(q) / 0.125)))
		for k in range(m):
			var at: Vector3 = p.lerp(q, (k + 0.5) / m)
			box(at.x - 0.007, at.y + KERB + 0.06, at.z - 0.007, 0.014, RAIL - KERB - 0.06, 0.014, IRON)
	for l: Array in [[l0, s0], [l1, s1]]:                    # a post at each end
		var e: Vector3 = _p3(float(l[0]), float(l[1]))
		box(e.x - 0.022, e.y + KERB - 0.01, e.z - 0.022, 0.044, RAIL - KERB + 0.05, 0.044, IRON)
	rails += 1

## what stops you along a stretch of the passage
func _tope(l0: float, s0: float, l1: float, s1: float, tall := 1.6) -> void:
	var p: Vector2 = _pp(l0, s0)
	var q: Vector2 = _pp(l1, s1)
	var mid: Vector2 = (p + q) / 2.0
	var dir: Vector2 = (q - p).normalized()
	solid(Vector3(mid.x, ground(mid.x, mid.y) + tall / 2.0 - 0.3, mid.y), Vector3(p.distance_to(q) + 0.1, tall, 0.14), atan2(-dir.y, dir.x))

## a spot of the passage in this frame: `l` metres in from the street along its north wall, `s` metres across from it
func _pp(l: float, s: float) -> Vector2:
	return _pa + _ul * l + _us * s

## the same, on the ground
func _p3(l: float, s: float) -> Vector3:
	var q: Vector2 = _pp(l, s)
	return Vector3(q.x, ground(q.x, q.y), q.y)

## the same, on the map
func paso_at(l: float, s: float) -> Vector2:
	var q: Vector2 = _pp(l, s)
	return spot(q.x, q.y)

## a solid body on an outline of the frame, from y0 to y1: its convex parts, or its triangles where Godot cannot split it
func _macizo(plan: PackedVector2Array, y0: float, y1: float) -> void:
	var parts_got: Array = Geometry2D.decompose_polygon_in_convex(plan)
	if parts_got.is_empty():
		var idx := Geometry2D.triangulate_polygon(plan)
		for t in range(0, idx.size(), 3):
			parts_got.append(PackedVector2Array([plan[idx[t]], plan[idx[t + 1]], plan[idx[t + 2]]]))
		by_triangles += 1
	for part: PackedVector2Array in parts_got:
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, y0, y1)
		bodies += 1

## how far a spot is from the line from p to q
func _off(at: Vector2, p: Vector2, q: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(at, p, q).distance_to(at)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

# ---------------- the fronts on the Calle de Ramón y Cajal ----------------
## the frame of a wall on the street from p to q, as far inside the map's line as the kit stands the others
func _frente(p: Vector2, q: Vector2) -> float:
	var dir: Vector2 = (q - p).normalized()
	var outv := Vector2(-dir.y, dir.x)
	return face(p - outv * INSET, q - outv * INSET)

## how high the street is before a spot of the front being built
func _under(x: float) -> float:
	var at: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return ground(at.x, at.z)

## The ground floor north of the mouth: the greengrocer under its yellow awning, the flats' door in its stone
## surround, the pastry shop -- its green board, the green box of its awning, its two beige shutters down.
func _bajo_norte(ln: float) -> void:
	var g1: float = _under(2.0)
	var g2: float = _under(4.45)
	var g3: float = _under(6.5)
	var g4: float = _under(10.0)
	var fw := Rect2(0.5, g1 + 0.75, 3.0, 1.8)
	var fd := Rect2(3.9, g2 + 0.03, 1.1, 2.52)
	var pd := Rect2(5.95, g3 + 0.03, 1.1, 2.42)
	var s1 := Rect2(7.9, g4 + 0.12, 1.6, 2.33)
	var s2 := Rect2(10.0, g4 + 0.12, 2.0, 2.33)
	masonry(0.0, ln, -2.0, GF, [fw, fd, pd, s1, s2], [], "revoco", "revoco")
	door_feet = [fd.position.y - g2, pd.position.y - g3]
	# the greengrocer: its window with the crates on a stand, its glass door, the awning, the board over it
	_cristal(fw, 2)
	box(fw.position.x - 0.05, fw.position.y - 0.07, 0.0, fw.size.x + 0.1, 0.07, 0.08, SILL_C)
	var stand: float = fw.position.y + 0.07
	for k in range(5):
		var cx: float = fw.position.x + 0.2 + k * 0.55
		for row in range(2):
			var cz: float = -0.175 + row * 0.11
			var cy: float = stand + 0.3 - row * 0.22
			box(cx, stand, cz - 0.04, 0.46, cy - stand, 0.1, 0x8a6a3e)
			box(cx, cy, cz - 0.04, 0.46, 0.1, 0.1, 0xa98552)
			box(cx + 0.03, cy + 0.1, cz - 0.03, 0.4, 0.05, 0.08, FRUIT[(k * 2 + row * 3) % FRUIT.size()])
	_puerta_cristal(fd)
	var a0 := 0.3
	var a1 := 5.2
	var ay: float = g1 + 2.95
	box(a0, ay - 0.06, 0.0, a1 - a0, 0.12, 0.1, 0xd0a52a)
	bar(Vector3((a0 + a1) / 2.0, ay, 0.1), Vector3((a0 + a1) / 2.0, ay - 0.36, 1.1), a1 - a0, 0.024, AWN_Y)
	box(a0, ay - 0.36 - 0.17, 1.09, a1 - a0, 0.15, 0.024, AWN_Y)
	for x: float in [a0 + 0.25, (a0 + a1) / 2.0, a1 - 0.25]:
		bar(Vector3(x, ay - 0.1, 0.1), Vector3(x, ay - 0.4, 1.07), 0.03, 0.03, ALU)
	awnings.append([spot((_xf * Vector3(a0, 0.0, 1.1)).x, (_xf * Vector3(a0, 0.0, 1.1)).z), spot((_xf * Vector3(a1, 0.0, 1.1)).x, (_xf * Vector3(a1, 0.0, 1.1)).z), level + ay - 0.53])
	box(0.6, g1 + 3.1, 0.0, 4.3, 0.36, 0.03, 0xf3efe2)
	_text("FRUTAS Y VERDURAS", Vector3(2.75, g1 + 3.28, 0.036), 64, 0x2f6a3a, 0.0045)
	# the flats' door
	_marco_puerta(pd, 0.16, STONE)
	_portal(pd, 0x5a4632)
	box(pd.end.x + 0.24, g3 + 1.3, 0.0, 0.14, 0.24, 0.03, ALU)
	box(pd.end.x + 0.26, g3 + 1.36, 0.03, 0.1, 0.1, 0.012, 0x3a4048)
	# the pastry shop
	for r: Rect2 in [s1, s2]:
		_persiana(r)
		box(r.position.x - 0.04, r.position.y - 0.12 - 0.0, 0.0, r.size.x + 0.08, 0.12, 0.05, SILL_C)
	var b0 := 7.7
	var b1 := 12.3
	var by: float = g4 + 2.52
	box(b0, by, 0.0, b1 - b0, 0.32, 0.3, SHOP_G)
	_text("MAZAPANES", Vector3((b0 + b1) / 2.0, by + 0.16, 0.306), 64, 0xf4f1e6, 0.0055)
	var n := int(round((b1 - b0) / 0.23))
	var w: float = (b1 - b0) / n
	for i in range(n):
		box(b0 + i * w, by - 0.13, 0.27, w, 0.13, 0.02, SHOP_G if i % 2 == 0 else 0xf1eee2)
	box(b0 + 0.2, g4 + 2.96, 0.0, b1 - b0 - 0.2, 0.5, 0.05, SHOP_G)
	box(b0 + 0.2, g4 + 2.96, 0.05, b1 - b0 - 0.2, 0.03, 0.012, 0xe9e2c8)
	box(b0 + 0.2, g4 + 3.43, 0.05, b1 - b0 - 0.2, 0.03, 0.012, 0xe9e2c8)
	var letrero := _text("Pastelería", Vector3((b0 + b1) / 2.0 + 0.1, g4 + 3.2, 0.056), 96, 0xf1e9cf, 0.0042)
	var script_font = load("res://assets/fuentes/KaushanScript-Regular.ttf")
	if script_font != null:
		letrero.font = script_font
	_aire(6.75, g3 + 2.78)
	shutters = 2

## The ground floor south of the mouth: the Paseo's name on its plate, the pink-framed window, the door with its grille
func _bajo_sur(ln: float) -> void:
	var g1: float = _under(1.35)
	var g2: float = _under(3.0)
	var win := Rect2(0.62, g1 + 0.9, 1.55, 1.6)
	var pd := Rect2(2.55, g2 + 0.03, 1.0, 2.37)
	masonry(0.0, ln, -2.0, GF, [win, pd], [], "revoco", "revoco")
	door_feet.append(pd.position.y - g2)
	_marco(win, 0.14, PINK)
	_cristal(win, 1)
	_marco_puerta(pd, 0.14, PINK)
	box(pd.position.x + 0.012, pd.position.y, -0.3, pd.size.x - 0.024, pd.size.y - 0.012, 0.02, 0x4a4238)
	for k in range(9):
		box(pd.position.x + 0.05 + k * (pd.size.x - 0.1 - 0.02) / 8.0, pd.position.y, -0.24, 0.02, pd.size.y - 0.03, 0.02, IRON)
	for y: float in [0.12, 1.05, 2.0]:
		box(pd.position.x + 0.012, pd.position.y + y, -0.245, pd.size.x - 0.024, 0.035, 0.03, IRON)
	box(pd.position.x, -2.0, 0.0, pd.size.x, 2.0 + pd.position.y - 0.012, 0.1, 0x9a988f)
	# the plate with the Paseo's name, on the pier by the mouth
	box(0.05, g1 + 2.18, 0.0, 0.4, 0.3, 0.02, 0xf3f0e6)
	box(0.05, g1 + 2.18, 0.02, 0.4, 0.02, 0.006, 0x2c4a7c)
	_text("PASEO DE", Vector3(0.25, g1 + 2.395, 0.024), 32, 0x1e2430, 0.0012)
	_text("SANCHO ÁLVAREZ", Vector3(0.25, g1 + 2.31, 0.024), 32, 0x1e2430, 0.0009)

## The three floors of brick over one stretch of front: `plan` is what each floor has along it, [what, from, how wide]
## ("t": a balcony set into the wall behind its parapet, "g": the glazed gallery over the mouth, "v": a window).
func _alto(ln: float, plan: Array) -> void:
	var holes: Array = []
	var list: Array = []
	for k in range(FLOORS.size()):
		var f: float = FLOORS[k]
		for it: Array in plan:
			var r := Rect2(float(it[1]), f + 1.05, float(it[2]), 1.3)
			if String(it[0]) == "t":
				r = Rect2(float(it[1]), f + 0.92, float(it[2]), 1.6)
			elif String(it[0]) == "g":
				r = Rect2(float(it[1]), f + 0.95, float(it[2]), 1.5)
			holes.append(r)
			list.append([String(it[0]), r, k])
	masonry(0.0, ln, GF, TOP - 0.02, holes, [], "ladrillo", "ladrillo")
	# the band over the ground floor: the parapet of the first floor, standing out; the cables along it
	box(0.0, GF - 0.07, 0.0, ln, 0.09, 0.16, "ladrillo_o")
	box(0.0, GF + 0.02, 0.0, ln, 0.8, 0.1, "ladrillo")
	box(0.0, GF + 0.82, 0.0, ln, 0.07, 0.14, "ladrillo_o")
	box(0.0, GF + 0.5, 0.1, ln, 0.022, 0.022, CABLE)
	box(0.0, GF + 0.56, 0.1, ln, 0.016, 0.016, CABLE)
	for k in range(1, FLOORS.size()):                     # a course at each floor above
		box(0.0, float(FLOORS[k]) - 0.08, 0.0, ln, 0.16, 0.04, "ladrillo_o")
	box(0.0, TOP - 0.3, 0.0, ln, 0.1, 0.06, "ladrillo_o")          # the courses under the eaves
	box(0.0, TOP - 0.2, 0.0, ln, 0.26, 0.14, "ladrillo_o")
	for i in range(list.size()):
		var what: String = list[i][0]
		var r: Rect2 = list[i][1]
		var k: int = list[i][2]
		if what == "t":
			_terraza(r, (i + k) % 3 != 2)
		elif what == "g":
			_galeria(r, k)
		else:
			_ventana(r, [0.35, 0.0, 0.6, 1.0, 0.2, 0.45, 0.0, 0.75][(i * 3 + k) % 8])

## a window of the floors above: white aluminium, its blind `drop` of the way down, its sill
func _ventana(r: Rect2, drop: float) -> void:
	box(r.position.x - 0.06, r.position.y - 0.06, 0.0, r.size.x + 0.12, 0.06, 0.07, SILL_C)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q: Array in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.16, w - 0.12, 0.16], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 2.0 - 0.03, y0 + 0.06, 0.06, h - 0.22]]:
		box(float(q[0]), float(q[1]), -0.265, float(q[2]), float(q[3]), 0.05, WHITE)
	if drop > 0.01:
		var d := maxf(0.12, (h - 0.16) * drop)
		box(x0 + 0.06, y0 + h - 0.16 - d, -0.2, w - 0.12, d, 0.02, BLIND)
		var y := y0 + h - 0.16 - d + 0.04
		while y < y0 + h - 0.19:
			box(x0 + 0.06, y, -0.18, w - 0.12, 0.014, 0.012, BLIND_D)
			y += 0.09
	windows += 1

## A balcony set into the front behind the brick parapet: its sides, ceiling and back of brick, a glazed door with its
## blind, a short white railing on the parapet, and on some a green awning half out.
func _terraza(r: Rect2, awn: bool) -> void:
	var t0 := r.position.x
	var tw := r.size.x
	var deep := 0.95
	box(t0 - 0.1, r.position.y - 0.12, -deep, 0.1, r.size.y + 0.22, deep - DEEP, "ladrillo")
	box(r.end.x, r.position.y - 0.12, -deep, 0.1, r.size.y + 0.22, deep - DEEP, "ladrillo")
	box(t0, r.end.y, -deep, tw, 0.1, deep - DEEP, "revoco")
	box(t0, r.position.y - 0.12, -deep, tw, 0.12, deep - DEEP, 0xa89a88)
	box(t0, r.position.y, -deep - 0.05, tw, r.size.y, 0.05, "ladrillo")
	var dx := t0 + (tw - 1.5) / 2.0
	box(dx, r.position.y, -deep, 1.5, r.size.y - 0.1, 0.02, GLASS)
	for q: Array in [[dx, 0.0, 0.06, r.size.y - 0.1], [dx + 1.44, 0.0, 0.06, r.size.y - 0.1], [dx + 0.06, r.size.y - 0.16, 1.38, 0.06], [dx + 0.72, 0.0, 0.06, r.size.y - 0.16]]:
		box(float(q[0]), r.position.y + float(q[1]), -deep + 0.02, float(q[2]), float(q[3]), 0.03, WHITE)
	box(dx + 0.012, r.position.y + r.size.y - 0.75, -deep + 0.062, 1.5 - 0.024, 0.65 - 0.012, 0.02, BLIND)
	# the railing on the parapet
	box(t0 + 0.012, r.position.y + 0.3, -0.1, tw - 0.024, 0.035, 0.04, WHITE)
	var n := int(round((tw - 0.1) / 0.13))
	for i in range(n + 1):
		box(t0 + 0.04 + i * (tw - 0.1) / n, r.position.y, -0.088, 0.016, 0.3, 0.016, WHITE)
	if awn:
		var xm := t0 + tw / 2.0
		box(t0, r.end.y - 0.1, 0.0, tw, 0.1, 0.08, 0xdcdcd6)
		bar(Vector3(xm, r.end.y - 0.04, 0.08), Vector3(xm, r.end.y - 0.62, 0.62), tw - 0.04, 0.02, AWN_G)
		box(t0 + 0.02, r.end.y - 0.62 - 0.13, 0.61, tw - 0.04, 0.12, 0.02, AWN_G)
	terraces += 1

## the glazed gallery over the mouth: white aluminium from side to side, a blind down in some of its lights
func _galeria(r: Rect2, k: int) -> void:
	box(r.position.x - 0.06, r.position.y - 0.06, 0.0, r.size.x + 0.12, 0.06, 0.07, SILL_C)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	var n := maxi(2, int(round(w / 0.85)))
	for i in range(n + 1):
		box(x0 + i * (w - 0.06) / n, y0, -0.265, 0.06, h, 0.05, WHITE)
	box(x0, y0, -0.265, w, 0.06, 0.05, WHITE)
	box(x0, y0 + h - 0.16, -0.265, w, 0.16, 0.05, WHITE)
	box(x0, y0 + 0.5, -0.265, w, 0.05, 0.05, WHITE)
	for i in range(n):
		var drop: float = [0.0, 0.5, 1.0, 0.25, 0.0, 0.7][(i * 2 + k * 3) % 6]
		if drop > 0.01:
			var d := (h - 0.16) * drop
			box(x0 + 0.06 + i * (w - 0.06) / n, y0 + h - 0.16 - d, -0.2, (w - 0.06) / n - 0.06, d, 0.02, BLIND)
	galleries += 1

## dark glass in aluminium in an opening, with `lights` panes side by side
func _cristal(r: Rect2, lights: int) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y + 0.012
	var h := r.size.y - 0.024
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q: Array in [[x0, y0, 0.05, h], [x0 + w - 0.05, y0, 0.05, h], [x0 + 0.05, y0 + h - 0.05, w - 0.1, 0.05], [x0 + 0.05, y0, w - 0.1, 0.05]]:
		box(float(q[0]), float(q[1]), -0.265, float(q[2]), float(q[3]), 0.04, ALU)
	for i in range(1, lights):
		box(x0 + w * i / lights - 0.025, y0 + 0.05, -0.265, 0.05, h - 0.1, 0.04, ALU)

## a shop's door of glass in aluminium, a long handle on it; its step
func _puerta_cristal(r: Rect2) -> void:
	_cristal(r, 1)
	box(r.position.x + 0.14, r.position.y + 0.85, -0.225, 0.03, 0.5, 0.04, 0xb9bcc0)
	box(r.position.x, -2.0, 0.0, r.size.x, 2.0 + r.position.y - 0.012, 0.1, 0x9a988f)

## the flats' door: dark aluminium, glass behind upright bars, a light over it; its step
func _portal(r: Rect2, hex: int) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q: Array in [[x0, y0, 0.07, h], [x0 + w - 0.07, y0, 0.07, h], [x0 + 0.07, y0 + h - 0.07, w - 0.14, 0.07], [x0 + 0.07, y0 + 2.0, w - 0.14, 0.06], [x0 + 0.07, y0, w - 0.14, 0.14]]:
		box(float(q[0]), float(q[1]), -0.265, float(q[2]), float(q[3]), 0.05, hex)
	for k in range(1, 5):
		box(x0 + 0.07 + (w - 0.14) * k / 5.0 - 0.012, y0 + 0.14, -0.265, 0.024, 2.0 - 0.14, 0.04, hex)
	box(x0 + w - 0.2, y0 + 0.9, -0.215, 0.03, 0.3, 0.04, 0xb9a26a)
	box(r.position.x, -2.0, 0.0, r.size.x, 2.0 + r.position.y - 0.012, 0.1, 0x9a988f)

## a roller shutter down in its opening: beige slats
func _persiana(r: Rect2) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	box(x0, r.position.y, -0.07, w, r.size.y - 0.012, 0.02, SHUTTER_B)
	var y := r.position.y + 0.05
	while y < r.end.y - 0.04:
		box(x0, y, -0.05, w, 0.012, 0.008, SHUTTER_D)
		y += 0.085
	box(x0, r.position.y, -0.05, w, 0.05, 0.02, SHUTTER_D)

## a flat frame round an opening, on the wall
func _marco(r: Rect2, fw: float, hex: int) -> void:
	box(r.position.x - fw, r.position.y - fw, 0.0, fw, r.size.y + 2.0 * fw, 0.03, hex)
	box(r.end.x, r.position.y - fw, 0.0, fw, r.size.y + 2.0 * fw, 0.03, hex)
	box(r.position.x, r.end.y, 0.0, r.size.x, fw, 0.03, hex)
	box(r.position.x, r.position.y - fw, 0.0, r.size.x, fw, 0.03, hex)

## the same round a door: its two sides to the ground, its head
func _marco_puerta(r: Rect2, fw: float, hex: int) -> void:
	box(r.position.x - fw, -2.0, 0.0, fw, 2.0 + r.end.y + fw, 0.03, hex)
	box(r.end.x, -2.0, 0.0, fw, 2.0 + r.end.y + fw, 0.03, hex)
	box(r.position.x, r.end.y, 0.0, r.size.x, fw, 0.03, hex)

## an air conditioner on its two brackets
func _aire(x: float, y: float) -> void:
	for bx: float in [x + 0.1, x + 0.67]:
		box(bx, y - 0.04, 0.0, 0.03, 0.04, 0.34, 0x6a6a6e)
	box(x, y, 0.03, 0.8, 0.55, 0.3, 0xd8d8d2)
	box(x + 0.08, y + 0.08, 0.33, 0.4, 0.39, 0.012, 0x9a9a96)
