extends "res://scripts/obra.gd"
## One side of the Paseo de Sancho Álvarez: the buildings of flats over shops that line the open lane between the block
## of Ramón y Cajal (cajal_5.gd) and the Calle Real (the user, 14 December 2026: "Se podría hacer el pasaje sancho
## álvarez?" and "Trazado real, por desgracia no hay fotos por dentro, solo las de google maps, habrá que inventar un
## poco"). Built by hand on the houses `sancho_n` (north side) and `sancho_s` (south side) of the map, which Texturas
## cut out of Catastro's block for it (14 Dec): the front runs along the house's own line, x from its first end, +z out
## into the lane.
##
## The lane climbs (the game's relief is 2.5 times the real one), so each side is a row of stretches, a new one
## wherever the ground has risen or fallen STEP, each standing level on the highest ground before it: a terrace on a
## slope. What the two mouths show of the inside (Street View, 2013-2024) is white render over a dado painted grey,
## shops in painted frames along the south side, and along the north side wooden doors in stone surrounds and windows
## behind iron grilles; the rest is made up to match. The shops carry their trade, not a name (the user's to give).
## No characters. No lights. Nothing is entered.

const STEP := 0.35                        # how much the ground may change along one stretch
const LONGEST := 7.4                      # ...and how long one may be
const TALL := 9.3                         # each stretch, from its floor to its eaves (the map's h)
const GF := 3.3                           # its first floor's foot
const F2 := 6.25                          # its second floor's
const INSET := 0.025                      # how far inside the map's line the kit stands a wall (ring_walls)
const TERRAZA := 0x8f8a80
const DADO := 0x8d8f92
const WHITE := 0xeeece6
const GLASS := 0x1f2a33
const ALU := 0x9a9c9e
const BLIND := 0xe9e4d2
const BLIND_D := 0xcfcabb
const SILL_C := 0xcfc8ba
const WOOD := 0x6e4a2c
const WOOD_D := 0x4a3020
const SHUT := 0x9a9c9c
const SHUT_D := 0x7f8182
const FRAMES := [0x9c7a3c, 0x3d5a4c, 0x733630, 0x3c4f6e]          # the shops' painted frames
const TRADES := ["MERCERÍA", "RELOJERO", "DROGUERÍA", "ARREGLOS"]

var house := ""                           # the map's house this stands on
var shops := false                        # the south side: shops along it (the north one has doors and grilled windows)
var fits := false                         # the map's outline still has the front's two ends
var long := 0.0                           # the front on the lane
var modules: Array = []                   # [x0, x1, floor, eaves, how much its ground changes] of each stretch, the heights over `level`
var parts := 0                            # the closed bodies built (one a stretch, unless the outline splits one)
var bodies := 0                           # its solid bodies...
var by_triangles := 0                     # ...and the outlines Godot could not split into convex parts (made of their triangles)
var doors := 0
var windows := 0                          # of the two floors above
var balconies := 0
var shop_fronts := 0
var grilles := 0                          # the ground floor's windows behind their iron
var door_feet: Array = []                 # how far each door's foot is over the lane before it

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the white render of the ground floors (no light of its own: the lane is open to the sky, and by night it would shine)
			m = Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95))
		"crema":            # the cream render of the floors above
			m = Tex.mat("painted_plaster_wall", Color(0.95, 0.89, 0.76))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	house = String(hd["id"])
	shops = house == "sancho_s"
	var o := Vector2(float(hd["o"][0]), float(hd["o"][1]))
	var u := Vector2(float(hd["u"][0]), float(hd["u"][1])).normalized()
	var out := Vector2(-u.y, u.x)
	long = float(hd["len"])
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(o.x, 0.0, o.y))
	level = MapData.height(o + u * (long / 2.0) + out * 0.5) + 0.02
	transform.origin.y = level
	W.add_child(self)
	var raw: Array = hd["pieces"][0]["ring"]
	var plan := PackedVector2Array()
	var ends := 0
	for i in range(0, raw.size(), 2):
		var q := _here(Vector2(float(raw[i]), float(raw[i + 1])))
		plan.append(q)
		if q.length() < 0.3 or q.distance_to(Vector2(long, 0.0)) < 0.3:
			ends += 1
	fits = ends == 2 and (hd["pieces"] as Array).size() == 1
	# where one stretch ends and the next begins: wherever the lane has climbed or dropped STEP
	var cuts: Array = [0.0]
	var lo: float = ground(0.25, 0.4)
	var hi: float = lo
	var at := 0.5
	while at < long - 0.25:
		var g: float = ground(at, 0.4)
		lo = minf(lo, g)
		hi = maxf(hi, g)
		var run: float = at - float(cuts[cuts.size() - 1])
		if (hi - lo > STEP and run >= 3.0) or run >= LONGEST:
			cuts.append(at)
			lo = g
			hi = g
		at += 0.5
	if long - float(cuts[cuts.size() - 1]) < 3.0 and cuts.size() > 1:        # a short last one: it shares what is left with the one before it
		cuts[cuts.size() - 1] = (float(cuts[cuts.size() - 2]) + long) / 2.0
	cuts.append(long)
	for k in range(cuts.size() - 1):
		var x0: float = cuts[k]
		var x1: float = cuts[k + 1]
		var foot := -99.0
		var low := 99.0
		for i in range(9):
			var g: float = ground(lerpf(x0, x1, i / 8.0), 0.4)
			foot = maxf(foot, g)
			low = minf(low, g)
		var rise: float = foot - low
		foot += 0.03
		var from: float = x0 - (60.0 if k == 0 else 0.0)
		var to: float = x1 + (60.0 if k == cuts.size() - 2 else 0.0)
		var strip := PackedVector2Array([Vector2(from, -80.0), Vector2(to, -80.0), Vector2(to, 80.0), Vector2(from, 80.0)])
		for part: PackedVector2Array in Geometry2D.intersect_polygons(plan, strip):
			if part.size() < 3 or Geometry2D.is_polygon_clockwise(part) != Geometry2D.is_polygon_clockwise(plan):
				continue
			var line: Array = Array(part)
			var skip: Array = []
			for i in range(line.size()):                 # (its side on the lane: built below with its openings)
				var p: Vector2 = line[i]
				var q: Vector2 = line[(i + 1) % line.size()]
				if absf(p.y) < 0.05 and absf(q.y) < 0.05 and p.distance_to(q) > 1.0:
					skip.append(i)
			ring_walls(line, -3.0, foot + GF, "revoco", skip)
			ring_walls(line, foot + GF, foot + TALL - 0.02, "crema", skip)
			flat(part, foot + TALL - 0.02, TERRAZA)
			_macizo(part, -3.0, foot + TALL)
			parts += 1
		var w: float = face(Vector2(x0, -INSET), Vector2(x1, -INSET))
		_bajo(k, w, foot)
		_alto(k, w, foot)
		home()
		modules.append([x0, x1, foot, foot + TALL, rise])
	_commit()

## how high the lane is before a spot of the front being built
func _under(x: float) -> float:
	var at: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return ground(at.x, at.z)

## The ground floor of a stretch `w` long, its floor at `foot`: white, a dado painted grey along it; shops on the
## south side, doors and grilled windows on the north one.
func _bajo(k: int, w: float, foot: float) -> void:
	var holes: Array = []
	var to_ground: Array = []                # the openings that reach the ground: [from, to] along the front
	if shops:
		var shut: bool = k % 3 == 1
		var tint: int = FRAMES[k % FRAMES.size()]
		var gd: float = _under(1.1)
		var door := Rect2(0.6, gd + 0.03, 1.0, foot + 2.55 - gd - 0.03)
		var wins: Array = []
		var from_x := 2.1
		while w - 0.6 - from_x >= 1.2 and wins.size() < 2:
			var ww: float = minf(4.2, w - 0.6 - from_x)
			wins.append(Rect2(from_x, foot + 0.95, ww, 1.6))
			from_x += ww + 0.7
		holes = [door] + wins
		to_ground.append([door.position.x - 0.12, door.end.x + 0.12])
		masonry(0.0, w, -3.0, foot + GF, holes, [], "revoco", "revoco")
		_marco_puerta(door, 0.12, tint)
		if shut:
			_persiana(door)
		else:
			_cristal(door, 1)
			box(door.position.x + 0.14, door.position.y + 0.85, -0.225, 0.03, 0.5, 0.04, 0xb9bcc0)
		box(door.position.x, -3.0, 0.0, door.size.x, 3.0 + door.position.y - 0.012, 0.1, 0x9a988f)
		for win: Rect2 in wins:
			_marco(win, 0.12, tint)
			if shut:
				_persiana(win)
			else:
				_cristal(win, maxi(1, int(round(win.size.x / 1.4))))
		if not wins.is_empty():
			var first: Rect2 = wins[0]
			box(first.position.x, foot + 2.78, 0.0, first.size.x, 0.4, 0.035, 0xd9d4c6 if shut else 0xf1ead6)
			if not shut:
				_text(TRADES[k % TRADES.size()], Vector3(first.get_center().x, foot + 2.98, 0.04), 64, tint, 0.0036)
		door_feet.append(door.position.y - gd)
		doors += 1
		shop_fronts += 1
	else:
		var kind: int = k % 3                 # 0: a door and its windows; 1: a blind side with windows only; 2: the wide door of an old yard
		var at := 0.8
		var gate := Rect2()
		var door := Rect2()
		if kind == 2 and w >= 4.4:
			gate = Rect2(at, _under(at + 1.2) + 0.03, 2.4, 2.4)
			holes.append(gate)
			to_ground.append([at - 0.1, at + 2.5])
			at += 3.2
		elif kind != 1:
			door = Rect2(at, _under(at + 0.55) + 0.03, 1.1, 2.3)
			holes.append(door)
			to_ground.append([at - 0.16, at + 1.26])
			at += 2.0
		var wins: Array = []
		while at + 1.5 <= w - 0.6:
			wins.append(Rect2(at, foot + 1.05, 1.5, 1.3))
			at += 2.7
		masonry(0.0, w, -3.0, foot + GF, holes + wins, [], "revoco", "revoco")
		if gate.size.x > 0.1:
			_marco_puerta(gate, 0.1, DADO)
			_puerta_madera(gate, 4)
			door_feet.append(gate.position.y - _under(gate.position.x + 1.2))
			doors += 1
		if door.size.x > 0.1:
			_marco_puerta(door, 0.16, STONE)
			_puerta_madera(door, 2)
			door_feet.append(door.position.y - _under(door.position.x + 0.55))
			doors += 1
		for win: Rect2 in wins:
			box(win.position.x - 0.06, win.position.y - 0.06, 0.0, win.size.x + 0.12, 0.06, 0.07, SILL_C)
			_cristal(win, 2)
			grille(win, 0.1)
			grilles += 1
	# the dado, between the openings that reach the ground
	to_ground.sort_custom(func(p, q): return float(p[0]) < float(q[0]))
	var from := 0.0
	for gap: Array in to_ground + [[w, w]]:
		if float(gap[0]) - from > 0.05:
			var top: float = maxf(_under(from), _under(float(gap[0]))) + 0.8
			box(from, -3.0, 0.0, float(gap[0]) - from, 3.0 + top, 0.02, DADO)
			if house == "sancho_n" and k == 0 and from == 0.0:
				_join_passage(foot, top)
		from = float(gap[1])

# The north front starts 13 cm beyond the end of the covered walk.
# Return just behind both wall skins, without extending either solid.
func _join_passage(foot: float, dado_top: float) -> void:
	var pier := _here(preload("res://scripts/cajal_5.gd").MOUTH[1])
	if pier.x >= 0.0 or pier.x < -0.25 or absf(pier.y) > 0.04:
		return
	var left := pier.x - INSET - 0.04
	var width := 0.04 - left
	box(left, -3.0, -0.23, width, 3.0 + foot + GF, 0.22, "revoco")
	box(left, foot + GF, -0.23, width, TALL - GF - 0.025, 0.22, "crema")
	box(left, -3.0, -0.04, width, 3.0 + dado_top, 0.05, DADO)

## The two floors above: windows with their blinds, one in three with a small balcony of iron
func _alto(k: int, w: float, foot: float) -> void:
	var n := maxi(1, int(floor(w / 2.7)))
	var holes: Array = []
	var list: Array = []
	for j in range(2):
		var f: float = foot + (GF if j == 0 else F2)
		for i in range(n):
			var cx: float = w * (i + 0.5) / n
			var balcony: bool = (i + j + k) % 3 == 0
			var r := Rect2(cx - 0.6, f + (0.12 if balcony else 1.0), 1.2, 2.15 if balcony else 1.25)
			holes.append(r)
			list.append([r, balcony, i + j * 3 + k])
	masonry(0.0, w, foot + GF, foot + TALL - 0.02, holes, [], "crema", "crema")
	box(0.0, foot + GF - 0.08, 0.0, w, 0.16, 0.05, SILL_C)
	box(0.0, foot + TALL - 0.24, 0.0, w, 0.12, 0.07, SILL_C)
	box(0.0, foot + TALL - 0.12, 0.0, w, 0.18, 0.16, SILL_C)
	for it: Array in list:
		var r: Rect2 = it[0]
		_ventana(r, [0.35, 0.0, 0.6, 1.0, 0.2, 0.45, 0.0, 0.75][int(it[2]) % 8], bool(it[1]))
		if bool(it[1]):
			box(r.position.x - 0.2, r.position.y - 0.12, 0.02, r.size.x + 0.4, 0.1, 0.4, 0xb9b3a6)
			box(r.position.x - 0.2, r.position.y + 0.9, 0.38, r.size.x + 0.4, 0.035, 0.035, IRON)
			var m := int(round((r.size.x + 0.4) / 0.12))
			for i in range(m + 1):
				box(r.position.x - 0.2 + i * (r.size.x + 0.4 - 0.016) / m, r.position.y - 0.02, 0.39, 0.016, 0.92, 0.016, IRON)
			for s: float in [r.position.x - 0.2, r.end.x + 0.2 - 0.03]:
				box(s, r.position.y + 0.9, 0.0, 0.03, 0.035, 0.38, IRON)
				for z: float in [0.13, 0.26]:
					box(s, r.position.y - 0.02, z, 0.016, 0.92, 0.016, IRON)
			balconies += 1

## a window (or a balcony's door) of the floors above: white aluminium, its blind `drop` of the way down, its sill
func _ventana(r: Rect2, drop: float, to_floor: bool) -> void:
	if not to_floor:
		box(r.position.x - 0.06, r.position.y - 0.06, 0.0, r.size.x + 0.12, 0.06, 0.07, SILL_C)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q: Array in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.16, w - 0.12, 0.16], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 2.0 - 0.03, y0 + 0.06, 0.06, h - 0.22]]:
		box(float(q[0]), float(q[1]), -0.265, float(q[2]), float(q[3]), 0.05, WHITE)
	if drop > 0.01:
		var d := maxf(0.12, (h - 0.16) * drop * (0.6 if to_floor else 1.0))
		box(x0 + 0.06, y0 + h - 0.16 - d, -0.2, w - 0.12, d, 0.02, BLIND)
		var y := y0 + h - 0.16 - d + 0.04
		while y < y0 + h - 0.19:
			box(x0 + 0.06, y, -0.18, w - 0.12, 0.014, 0.012, BLIND_D)
			y += 0.09
	windows += 1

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

## a door of wood in `leaves` leaves, each with its two panels; its step
func _puerta_madera(r: Rect2, leaves: int) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	box(x0, r.position.y, -0.2, w, r.size.y - 0.012, 0.04, WOOD)
	var lw: float = w / leaves
	for i in range(leaves):
		for band: Array in [[0.12, 0.42], [0.5, 0.92]]:
			box(x0 + i * lw + 0.08, r.position.y + r.size.y * float(band[0]), -0.16, lw - 0.16, r.size.y * (float(band[1]) - float(band[0])), 0.012, WOOD_D)
	box(x0 + lw - 0.09, r.position.y + 1.0, -0.16, 0.03, 0.14, 0.05, 0xb9a26a)
	box(r.position.x, -3.0, 0.0, r.size.x, 3.0 + r.position.y - 0.012, 0.08, 0x9a988f)

## a roller shutter down in its opening
func _persiana(r: Rect2) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	box(x0, r.position.y, -0.07, w, r.size.y - 0.012, 0.02, SHUT)
	var y := r.position.y + 0.05
	while y < r.end.y - 0.04:
		box(x0, y, -0.05, w, 0.012, 0.008, SHUT_D)
		y += 0.085

## a flat frame round an opening, on the wall
func _marco(r: Rect2, fw: float, hex: int) -> void:
	box(r.position.x - fw, r.position.y - fw, 0.0, fw, r.size.y + 2.0 * fw, 0.03, hex)
	box(r.end.x, r.position.y - fw, 0.0, fw, r.size.y + 2.0 * fw, 0.03, hex)
	box(r.position.x, r.end.y, 0.0, r.size.x, fw, 0.03, hex)
	box(r.position.x, r.position.y - fw, 0.0, r.size.x, fw, 0.03, hex)

## the same round a door: its two sides to the ground, its head
func _marco_puerta(r: Rect2, fw: float, hex: int) -> void:
	box(r.position.x - fw, -3.0, 0.0, fw, 3.0 + r.end.y + fw, 0.03, hex)
	box(r.end.x, -3.0, 0.0, fw, 3.0 + r.end.y + fw, 0.03, hex)
	box(r.position.x, r.end.y, 0.0, r.size.x, fw, 0.03, hex)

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

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)
