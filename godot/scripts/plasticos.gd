extends "res://scripts/obra.gd"
## «Plásticos Gaspar», the plastics works on the south side of the Calle de las Viñas (the user, 6 December 2026, through
## Texturas: «esa nave es de Plásticos [...], que consta de varias naves y una casa de ladrillo, mejor esa parte que la
## refine Petril [...] la llamaremos Plásticos Gaspar»). Three of its pieces by hand, each an instance of this script:
##   - "casa": the house of pale salmon brick on the street (house vin_43 of the map, Catastro 3988014, 1999): one floor
##     on a foot of stone, barred windows in stone surrounds, an iron door, a wooden garage door, a brick cornice with
##     teeth under a low roof of tiles; over it two little towers, the taller with twin arched windows to the street
##     and a chimney with its hat, the lower with a round window; and, from its east corner, the yard's sliding gate of
##     bars with the firm's name cut in iron along its top;
##   - "oficina": the office of two floors at the head of the old naves (sie_pl_of, Catastro 3988003 part 6): white,
##     barred windows below, the firm's name painted big and red along the band at its top, a flat roof;
##   - "nave": the nave of white panels beside it, its gable to the street (sie_pl_p, part 1: «0 plantas» for the
##     Catastro, a closed nave in the user's screenshots), a big doorway open on the dark inside and a small door.
## The naves behind and the back yards stay as Texturas left them (sie_pl_o, sie_pl_e, sie_pl_y): not seen from the
## street. The old wall of rammed earth and the meters' pillar east of the yard are house vin_41's, not this script's;
## the blue sign, the lamp, the bins and the cars neither.
##
## Sources: the user's three screenshots (Street View, April 2021: guion/fotos/plasticos_gaspar/), Street View 2025 and
## 2026, the orthophoto and the Catastro's parts (tools/casas/3988003VJ5638N, 3988014VJ5638N). The towers' plan is
## the Catastro's parts 4 and 7 squared off; which tower is the taller, the heights and the house's back are from the
## photos' proportions, roughly. No real name, logo, number or phone: the name is the game's.

const NAME := "PLÁSTICOS GASPAR"
const KEYS := {"casa": "vin_43", "oficina": "sie_pl_of", "nave": "sie_pl_p"}
# the house: its outline's corners on the map (the street front from H_NW to H_SE)
const H_NW := Vector2(-311.12, 305.53)
const H_SE := Vector2(-294.66, 316.66)
const H_BACK_E := Vector2(-301.25, 326.47)
const H_BACK_M := Vector2(-309.41, 323.5)
const H_BACK_W := Vector2(-315.34, 319.55)
const H_SIDE_W := Vector2(-313.05, 311.95)
# the office (its street front from O_E to O_W) and the nave (its gable from N_E to N_W)
const O_E := Vector2(-297.65, 336.74)
const O_W := Vector2(-314.63, 331.68)
const O_BW := Vector2(-316.26, 337.12)
const O_BE := Vector2(-299.28, 342.18)
const N_E := Vector2(-283.7, 340.9)
const N_W := Vector2(-297.6, 336.7)
const N_BW := Vector2(-303.67, 356.8)
const N_BE := Vector2(-289.77, 361.0)

const EAVE := 3.8               # the house's eaves
const PITCH := 0.22             # its low roof
const EO := 0.4
const PLINTH := 0.55
const TOWER_HI := 7.3           # the taller tower's eaves (Catastro part 4)...
const TOWER_LO := 6.6           # ...and the lower one's (part 7)
const T_PITCH := 0.45
const GATE := 7.5               # the gate's length along the street from the house's east corner
const OFFICE_H := 6.4
const BAND := 1.25              # the band of the name along the office's top
const NAVE_EAVE := 5.0
const NAVE_RIDGE := 7.2

const LADRILLO_C := Color(1.2, 1.3, 1.5)          # (casas.gd's «brick_rose», the pale pink facing brick since 2005)
const PIEDRA := 0xd8c8a6
const HIERRO := 0x2a2622
const MADERA := 0x6a4a30
const GLASS := 0x1f2a33
const BLANCO := 0xf0f0ec
const ROJO := 0xc8401e
const BORDILLO := 0xb9b4a8               # the kerb (casas.gd's)

var kind := ""
var fits := false
var openings := 0
var door_feet: Array = []           # [the door's middle on the map, its sill over the level]
var tops := {}                      # what stands where how high (for the self-test): name -> [map point, top over the level]
var sign_text := ""
var gate_text := ""
var _u := Vector2.ZERO              # the house's street, along...
var _v := Vector2.ZERO              # ...and into the plot
var paved := 0.0                    # the pavement laid before the house and the gate, m² (self-test)
var saffron_spot := Vector2.INF     # the nave's hidden saffron (in the game's flowers, "id": "gaspar")

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # pale salmon facing brick
			var nm := Tex.pick("brick_rose")
			if nm != "":
				m = _glow(Tex.mat(nm, LADRILLO_C if Tex.info(nm.get_slice("@", 0))["tint"] else Color.WHITE), 0.06)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = LADRILLO_C
				m = bm
		"piedra":           # the foot and the surrounds, pale stone
			m = _glow(Tex.mat("granular_concrete", Color(0.95, 0.88, 0.74)), 0.06)
		"blanco":           # the office's render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.97, 0.95)), 0.1)
		"franja":           # the band of the name, cream
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.9, 0.76)), 0.1)
		"panel":            # the nave's white sheet panels
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.93, 0.94, 0.94)
			pm.roughness = 0.6
			pm.metallic = 0.2
			m = _glow(pm, 0.08)
		"acera":            # the pavement before the house, as casas.gd lays it
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"chapa":            # the nave's roof, light grey sheet
			var cm := StandardMaterial3D.new()
			cm.albedo_color = Color(0.78, 0.8, 0.8)
			cm.roughness = 0.5
			cm.metallic = 0.35
			m = _glow(cm, 0.05)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, what: String) -> void:
	W = world
	kind = what
	var hd: Dictionary = {}
	for h in MapData.houses:
		if String(h["id"]) == String(KEYS.get(what, "")):
			hd = h
	if hd.is_empty():
		push_warning("plasticos.gd: no house %s in the map" % KEYS.get(what, ""))
		return
	var want: Array = {"casa": [H_NW, H_SE, H_BACK_E, H_BACK_M, H_BACK_W, H_SIDE_W], "oficina": [O_E, O_W, O_BW, O_BE], "nave": [N_E, N_W, N_BW, N_BE]}[what]
	var found := 0
	for q: Vector2 in want:
		for pc in hd["pieces"]:
			var raw: Array = pc["ring"]
			for i in range(0, raw.size(), 2):
				if Vector2(float(raw[i]), float(raw[i + 1])).distance_to(q) < 0.08:
					found += 1
					break
	fits = found >= want.size()
	if not fits:
		push_warning("plasticos.gd: the map's outline of %s is not the expected one" % KEYS[what])
		return
	_u = (H_SE - H_NW).normalized()
	_v = Vector2(-_u.y, _u.x)
	var front: Array = {"casa": [H_NW, H_SE], "oficina": [O_W, O_E], "nave": [N_W, N_E]}[what]
	var g := 0.0
	for t in range(5):
		g += MapData.height(Vector2(front[0]).lerp(front[1], t / 4.0)) / 5.0
	level = g + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	match what:
		"casa":
			_casa()
		"oficina":
			_oficina()
		"nave":
			_nave()
	home()
	_commit()

# ---------------- shared ----------------
## the house's frame: s along its street front from the north-west corner, d into the plot
func _hp(s: float, d: float) -> Vector2:
	return H_NW + _u * s + _v * d

## the ground at a front's x (0.3 m out), over the level
func _pie(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.3)
	return MapData.foot(Vector2(p.x, p.z)) - level

func _map(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

## a front from a to b with +z out, away from `mid` (the building's middle); returns its length
func _frente(a: Vector2, b: Vector2, mid: Vector2) -> float:
	var d := (b - a).normalized()
	if Vector2(-d.y, d.x).dot((a + b) / 2.0 - mid) < 0.0:
		return face(b, a)
	return face(a, b)

static func _centro(pts: Array) -> Vector2:
	var c := Vector2.ZERO
	for p: Vector2 in pts:
		c += p / float(pts.size())
	return c

static func _cruce(p: Vector2, u: Vector2, r: Vector2, v: Vector2) -> Vector2:
	var t := (r - p).cross(v) / u.cross(v)
	return p + u * t

static func _corta(poly: PackedVector2Array, c: float, gr: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := poly.size()
	for i in range(n):
		var p := poly[i]
		var q := poly[(i + 1) % n]
		var fp := c + gr.dot(p)
		var fq := c + gr.dot(q)
		if fp <= 0.0:
			if out.is_empty() or out[out.size() - 1].distance_to(p) > 0.0005:
				out.append(p)
		if (fp < 0.0 and fq > 0.0) or (fp > 0.0 and fq < 0.0):
			var r := p.lerp(q, fp / (fp - fq))
			if out.is_empty() or out[out.size() - 1].distance_to(r) > 0.0005:
				out.append(r)
	if out.size() > 1 and out[0].distance_to(out[out.size() - 1]) < 0.0005:
		out.remove_at(out.size() - 1)
	return out

static func _alto(pl: Array, p: Vector2) -> float:
	return float(pl[0]) + (pl[1] as Vector2).dot(p)

## a roof of tiles hipped all round a convex outline (map points): each side's plane rising from its eaves' line,
## `eo` out of the wall at height ye, the lowest of them wins; ridge tiles along the creases, the soffit under the
## overhang. Returns its top.
func _tejado(pts: Array, ye: float, pitch: float, eo: float) -> float:
	home()
	var mid := _centro(pts)
	var lines: Array = []
	for i in range(pts.size()):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var u := (b - a).normalized()
		var o := Vector2(u.y, -u.x)
		if o.dot((a + b) / 2.0 - mid) < 0.0:
			o = -o
		lines.append([a + o * eo, u, o])
	var foot := PackedVector2Array()
	for i in range(lines.size()):
		var l0: Array = lines[(i - 1 + lines.size()) % lines.size()]
		var l1: Array = lines[i]
		foot.append(_cruce(l0[0], l0[1], l1[0], l1[1]))
	var planes: Array = []
	for l: Array in lines:
		var p0: Vector2 = l[0]
		var o: Vector2 = l[2]
		planes.append([ye + pitch * p0.dot(o), -o * pitch])
	var top := ye
	var regions: Array = []
	for i in range(planes.size()):
		var pa: Array = planes[i]
		var poly := foot
		for j in range(planes.size()):
			if j != i:
				var pb: Array = planes[j]
				poly = _corta(poly, float(pa[0]) - float(pb[0]), (pa[1] as Vector2) - (pb[1] as Vector2))
		regions.append([poly, i])
		for k in range(1, poly.size() - 1):
			var a := poly[0]
			var b := poly[k]
			var c := poly[k + 1]
			if absf((b - a).cross(c - a)) < 0.0004:
				continue
			roof([Vector3(a.x, _alto(pa, a), a.y), Vector3(b.x, _alto(pa, b), b.y), Vector3(c.x, _alto(pa, c), c.y)])
		for p: Vector2 in poly:
			top = maxf(top, _alto(pa, p))
	var done := {}
	for r: Array in regions:
		var poly: PackedVector2Array = r[0]
		var i: int = r[1]
		var pa: Array = planes[i]
		for k in range(poly.size()):
			var p := poly[k]
			var q := poly[(k + 1) % poly.size()]
			if p.distance_to(q) < 0.05:
				continue
			var m := (p + q) / 2.0
			var rim := false
			for e in range(foot.size()):
				if Geometry2D.get_closest_point_to_segment(m, foot[e], foot[(e + 1) % foot.size()]).distance_to(m) < 0.01:
					rim = true
			if rim:
				continue
			var key := "%.1f_%.1f" % [m.x, m.y]
			if done.has(key):
				continue
			done[key] = true
			ridge(Vector3(p.x, _alto(pa, p), p.y), Vector3(q.x, _alto(pa, q), q.y))
	for i in range(pts.size()):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var ea: Vector2 = foot[i]
		var eb: Vector2 = foot[(i + 1) % foot.size()]
		quad(Vector3(a.x, ye - 0.012, a.y), Vector3(b.x, ye - 0.012, b.y), Vector3(eb.x, ye - 0.012, eb.y), Vector3(ea.x, ye - 0.012, ea.y), "ladrillo", Vector3.DOWN)
	return top

## a hole's stone surround on the front being built: the jambs, the head, the sill (a hair over the hole's floor)
func _marco(r: Rect2, sill := true) -> void:
	box(r.position.x - 0.12, r.position.y, 0.0, 0.12, r.size.y + 0.14, 0.035, "piedra")
	box(r.end.x, r.position.y, 0.0, 0.12, r.size.y + 0.14, 0.035, "piedra")
	box(r.position.x, r.end.y, 0.0, r.size.x, 0.14, 0.035, "piedra")
	if sill:
		box(r.position.x - 0.16, r.position.y - 0.06, -0.1, r.size.x + 0.32, 0.064, 0.145, "piedra")      # (clear of the bars' foot)

## a barred window in its surround
func _ventana(r: Rect2, bars := true) -> void:
	window(r, 0x6a6a62, GLASS, 1)
	_marco(r)
	if bars:
		grille(r, 0.07, HIERRO)
	openings += 1

# ---------------- the house ----------------
func _casa() -> void:
	var outline: Array = [H_NW, H_SE, H_BACK_E, H_BACK_M, H_BACK_W, H_SIDE_W]     # (its notches behind filled: mine)
	var mid := _centro(outline)
	var top := EAVE + PITCH * EO - 0.005
	# the street front: from the east corner (x 0) to the west
	var ln := _frente(H_NW, H_SE, mid)
	var ops := [[1.99, 0.8, 1.2, 2.2, "v"], [5.96, 1.0, 1.0, 2.2, "v"], [8.94, 1.0, 0.0, 2.3, "p"], [12.9, 1.4, 1.0, 2.2, "v"], [17.5, 2.6, 0.0, 2.4, "g"]]
	var holes: Array = []
	var rects: Array = []
	for q: Array in ops:
		var x0: float = ln - float(q[0]) - float(q[1]) / 2.0
		var y0: float = float(q[2])
		if String(q[4]) != "v":
			y0 = _pie(x0 + float(q[1]) / 2.0) + 0.005
		var r := Rect2(x0, y0, float(q[1]), float(q[3]) - y0)
		rects.append([r, String(q[4])])
		holes.append(Rect2(r.position.x, r.position.y - (0.3 if String(q[4]) != "v" else 0.0), r.size.x, r.size.y + (0.3 if String(q[4]) != "v" else 0.0)))
	masonry(0.0, ln, -1.5, top, holes, [], "ladrillo", "ladrillo")
	_zocalo(ln, rects, 0.55)
	cornice(0.0, ln, EAVE + PITCH * (EO - 0.27) - 0.005, true, "ladrillo")
	for rq: Array in rects:
		var r: Rect2 = rq[0]
		match String(rq[1]):
			"v":
				_ventana(r)
				box(r.position.x + 0.1, 0.12, 0.004, r.size.x - 0.2, 0.2, 0.02, 0x1e1c1a)             # the cellar's vent below...
				for k in range(int((r.size.x - 0.2) / 0.08)):                                           # ...barred
					box(r.position.x + 0.14 + k * 0.08, 0.12, 0.026, 0.014, 0.2, 0.014, HIERRO)
			"p":
				box(r.position.x, r.position.y, -0.2, r.size.x, r.size.y, 0.03, 0x1a1816)               # the iron door, barred over glass
				for k in range(int(r.size.x / 0.1) + 1):
					box(r.position.x + 0.03 + k * 0.1, r.position.y + 0.004, -0.17, 0.02, r.size.y - 0.008, 0.02, HIERRO)
				for yy: float in [0.6, 1.4, 2.0]:
					box(r.position.x, r.position.y + yy, -0.17, r.size.x, 0.04, 0.025, HIERRO)
				_marco(r, false)
				box(r.position.x - 0.05, r.position.y - 0.3, -0.2, r.size.x + 0.1, 0.3, 0.26, "piedra")   # its step
				door_feet.append([_map(r.position.x + r.size.x / 2.0, 0.0), r.position.y])
				openings += 1
			"g":
				box(r.position.x, r.position.y, -0.2, r.size.x, r.size.y, 0.03, MADERA)                 # the garage door, planks
				var x := r.position.x + 0.12
				while x < r.end.x - 0.05:
					box(x, r.position.y + 0.004, -0.172, 0.02, r.size.y - 0.008, 0.004, 0x4a3220)
					x += 0.14
				_marco(r, false)
				box(r.position.x - 0.05, r.position.y - 0.3, -0.2, r.size.x + 0.1, 0.3, 0.26, "piedra")
				door_feet.append([_map(r.position.x + r.size.x / 2.0, 0.0), r.position.y])
				openings += 1
	home()
	# the east side, on the yard: three barred windows
	ln = _frente(H_SE, H_BACK_E, mid)
	var side: Array = []
	for c: float in [3.0, 6.0, 9.0]:
		side.append(Rect2(c - 0.45, 1.1, 0.9, 1.0))
	masonry(0.0, ln, -1.5, top, side, [], "ladrillo", "ladrillo")
	_zocalo(ln, [], 0.553)
	for r: Rect2 in side:
		_ventana(r)
	home()
	# the back and the west side, plain
	for e: Array in [[H_BACK_E, H_BACK_M], [H_BACK_M, H_BACK_W], [H_BACK_W, H_SIDE_W], [H_SIDE_W, H_NW]]:
		var l2 := _frente(e[0], e[1], mid)
		masonry(0.0, l2, -1.5, top, [], [], "ladrillo", "ladrillo")
		home()
	_tejado(outline, EAVE, PITCH, EO)
	tops["casa"] = [_hp(3.0, 3.0), EAVE]
	_prism(outline, -2.0, EAVE)
	# the two towers over it
	var hi := _torre([_hp(13.0, 4.4), _hp(16.27, 4.4), _hp(16.27, 7.5), _hp(15.05, 8.73), _hp(13.0, 8.73)], TOWER_HI, "arcos")
	var lo := _torre([_hp(8.3, 5.2), _hp(13.0, 5.2), _hp(13.0, 10.3), _hp(7.5, 10.3), _hp(7.5, 6.0)], TOWER_LO, "ojo")
	tops["torre alta"] = [_hp(14.6, 6.5), TOWER_HI]
	tops["torre baja"] = [_hp(10.3, 7.8), TOWER_LO]
	_chimenea(_hp(14.4, 6.3), hi + 0.9)
	_chimenea(_hp(9.0, 9.2), lo + 0.5)
	_cancela()
	_acera()

## the pavement from the house's front and the gate out to the kerb, as casas.gd lays it before the houses it
## builds (a house built by hand is left out of its pavements, and the street's ribbon stops short of the wall:
## the user, 6/12, «arregla esas tres cosas»): 3 cm over the ground, the kerb 5 cm, 22 cm wide
func _acera() -> void:
	home()
	var total := H_NW.distance_to(H_SE) + GATE + 0.1
	var n := maxi(1, int(ceil(total / 2.0)))
	var ss: Array = []
	var deep: Array = []
	for i in range(n + 1):
		var sa := total * i / n
		var dd := MapData.road_edge_dist(_hp(sa, -0.3)) + 0.3
		ss.append(sa)
		deep.append(dd if dd > 0.5 and dd < 11.0 else 0.0)
	for i in range(n):
		if float(deep[i]) <= 0.0 or float(deep[i + 1]) <= 0.0:
			continue
		var sa: float = ss[i]
		var sb: float = ss[i + 1]
		var da: float = deep[i]
		var db: float = deep[i + 1]
		_pave(_hp(sa, 0.02), _hp(sb, 0.02), _hp(sb, -(db - 0.2)), _hp(sa, -(da - 0.2)), 0.03, "acera")
		_pave(_hp(sa, -(da - 0.2)), _hp(sb, -(db - 0.2)), _hp(sb, -(db + 0.02)), _hp(sa, -(da + 0.02)), 0.05, BORDILLO)

## a piece of pavement on the ground, its four corners on the map, `lift` over the ground (normal up whichever way
## round the corners go)
func _pave(a: Vector2, b: Vector2, c: Vector2, d: Vector2, lift: float, key) -> void:
	var pts := [a, b, c, d]
	if (b - a).cross(d - a) > 0.0:
		pts = [a, d, c, b]
	var v3: Array = []
	for q: Vector2 in pts:
		v3.append(Vector3(q.x, MapData.height(q) - level + lift, q.y))
	quad(v3[0], v3[1], v3[2], v3[3], key, Vector3.UP)
	if key is String and key == "acera":
		paved += absf((b - a).cross(d - a)) / 2.0 + absf((c - b).cross(d - b)) / 2.0

## the foot of stone along the front being built, broken by the doors; its top at `y`
func _zocalo(ln: float, rects: Array, y: float) -> void:
	var xs := [0.0]
	for rq: Array in rects:
		if String(rq[1]) != "v":
			var r: Rect2 = rq[0]
			xs.append(r.position.x - 0.12)
			xs.append(r.end.x + 0.12)
	xs.append(ln)
	for i in range(0, xs.size(), 2):
		var a: float = xs[i]
		var b: float = xs[i + 1]
		if b - a > 0.02:
			box(a, minf(_pie(a), _pie(b)) - 0.3, 0.0, b - a, y - minf(_pie(a), _pie(b)) + 0.3, 0.03, "piedra")

## a little tower of brick rising out of the low roof: its walls, a band and teeth under its eaves, its hipped roof;
## `what` the window to the street (twin arches or a round window). Returns its top.
func _torre(pts: Array, eave: float, what: String) -> float:
	var mid := _centro(pts)
	var top := eave + T_PITCH * 0.35 - 0.005
	for i in range(pts.size()):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var ln := _frente(a, b, mid)
		var street := i == 0
		var holes: Array = []
		var cx := ln / 2.0
		var spring := eave - 1.3
		if street and what == "arcos":
			for s: float in [-1.0, 1.0]:
				holes.append(Rect2(cx + s * 0.31 - 0.2, spring - 0.95, 0.4, 0.95 + 0.2))
		masonry(0.0, ln, EAVE - 0.6, top, holes, [], "ladrillo", "ladrillo")
		box(-0.06, eave - 0.28, 0.0, ln + 0.12, 0.2, 0.06, "ladrillo")                       # the band under the eaves...
		var n := int(ln / 0.16)
		for k in range(n):                                                                    # ...and its teeth
			box((k + 0.5) * ln / n - 0.045, eave - 0.38, 0.0, 0.09, 0.09, 0.045, "ladrillo")
		if street and what == "arcos":
			for s: float in [-1.0, 1.0]:
				var c := cx + s * 0.31
				box(c - 0.2, spring - 0.95, -0.25, 0.4, 1.15, 0.02, GLASS)
				spandrels(c, spring, 0.2, 0.002, "ladrillo")
				box(c - 0.24, spring - 0.95 - 0.056, -0.08, 0.48, 0.06, 0.14, "piedra")
			box(cx - 0.05, spring - 0.95, -0.03, 0.1, 1.0, 0.06, "piedra")                    # the column between
			openings += 1
		elif (street and what == "ojo") or (i == 1 and what == "arcos"):
			_ojo(cx, eave - 1.0, 0.3)
		home()
	var t := _tejado(pts, eave, T_PITCH, 0.35)
	_prism(pts, EAVE - 0.6, eave)
	return t

## a round window flat on the front being built: a ring of stone, the dark glass
func _ojo(cx: float, cy: float, r: float) -> void:
	var n := 16
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		tri(Vector3(cx, cy, 0.012), Vector3(cx + r * cos(a0), cy + r * sin(a0), 0.012), Vector3(cx + r * cos(a1), cy + r * sin(a1), 0.012), GLASS, Vector3(0, 0, 1))
		var m := (a0 + a1) / 2.0
		var t := Transform3D(Basis(Vector3(0, 0, 1), m), Vector3(cx + (r + 0.07) * cos(m), cy + (r + 0.07) * sin(m), 0.02))
		tbox(t.scaled_local(Vector3(0.14, 2.0 * (r + 0.14) * sin(PI / n) + 0.01, 0.04)), "piedra")
	openings += 1

## a brick chimney with a little roof of tiles on four posts
func _chimenea(at: Vector2, h: float) -> void:
	home()
	var s := 0.24
	var y0 := EAVE
	box(at.x - s, y0, at.y - s, 2.0 * s, h - y0, 2.0 * s, "ladrillo")
	for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		box(at.x + float(q[0]) * (s - 0.04) - 0.04, h, at.y + float(q[1]) * (s - 0.04) - 0.04, 0.08, 0.22, 0.08, "ladrillo")
	var e := s + 0.1
	var c := Vector3(at.x, h + 0.42, at.y)
	var corners := [Vector3(at.x - e, h + 0.22, at.y - e), Vector3(at.x + e, h + 0.22, at.y - e), Vector3(at.x + e, h + 0.22, at.y + e), Vector3(at.x - e, h + 0.22, at.y + e)]
	for i in range(4):
		roof([corners[i], corners[(i + 1) % 4], c])
	box(at.x - e, h + 0.2, at.y - e, 2.0 * e, 0.02, 2.0 * e, "ladrillo")

## the yard's sliding gate, from the house's east corner along the street: bars over a plate, a rail at the top with
## the firm's name cut in iron between two bars, a post at its end
func _cancela() -> void:
	var a := H_SE + _u * GATE
	var ln := face(a, H_SE)                          # (+z to the street; x from the far end to the house)
	var g := _pie(ln / 2.0)
	var z := 0.15
	box(0.0, g, z, ln, 0.25, 0.03, HIERRO)
	for yy: float in [g + 0.3, g + 1.62, g + 2.04]:
		box(0.0, yy, z - 0.01, ln, 0.045, 0.05, HIERRO)
	var x := 0.06
	while x < ln - 0.04:
		box(x, g + 0.25, z, 0.022, 1.82, 0.022, HIERRO)
		x += 0.11
	box(-0.05, g - 0.2, z - 0.04, 0.1, 2.35, 0.1, HIERRO)                               # its post
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Rockwell", "Georgia", "DejaVu Serif", "serif"])
	font.font_weight = 700
	var l := _text(NAME, Vector3(ln / 2.0, g + 1.84, z + 0.035), 72, HIERRO, 0.0032)
	l.font = font
	l.double_sided = true
	gate_text = NAME
	var p0 := _map(-0.1, z - 0.1)
	var p1 := _map(ln, z - 0.1)
	var p2 := _map(ln, z + 0.1)
	var p3 := _map(-0.1, z + 0.1)
	_prism([p0, p1, p2, p3], g - 0.5, g + 2.1)
	home()

# ---------------- the office ----------------
func _oficina() -> void:
	var outline: Array = [O_E, O_W, O_BW, O_BE]
	var mid := _centro(outline)
	var ln := _frente(O_W, O_E, mid)                 # (x from the east end)
	var holes: Array = []
	var d := Rect2(ln * 0.25 - 0.5, _pie(ln * 0.25) + 0.005, 1.0, 2.2)
	holes.append(Rect2(d.position.x, d.position.y - 0.3, d.size.x, d.size.y + 0.3))
	var lower: Array = []
	for f: float in [0.5, 0.75]:
		lower.append(Rect2(ln * f - 0.6, 1.1, 1.2, 1.0))
	var upper: Array = []
	for f: float in [0.25, 0.5, 0.75]:
		upper.append(Rect2(ln * f - 0.5, 3.6, 1.0, 1.0))
	masonry(0.0, ln, -1.5, OFFICE_H, holes + lower + upper, [], "blanco", "blanco")
	box(0.0, minf(_pie(0.0), _pie(ln)) - 0.3, 0.0, d.position.x - 0.004, 0.4 - minf(_pie(0.0), _pie(ln)) + 0.3, 0.025, 0xc8c4bc)   # a grey foot
	box(d.end.x + 0.004, minf(_pie(0.0), _pie(ln)) - 0.3, 0.0, ln - d.end.x - 0.004, 0.4 - minf(_pie(0.0), _pie(ln)) + 0.3, 0.025, 0xc8c4bc)
	box(d.position.x, d.position.y, -0.2, d.size.x, d.size.y, 0.03, 0x6a6e72)            # the door, grey metal
	box(d.position.x + 0.82, d.position.y + 1.0, -0.17, 0.1, 0.03, 0.04, 0xb0b0b0)
	box(d.position.x - 0.05, d.position.y - 0.3, -0.2, d.size.x + 0.1, 0.3, 0.26, 0xc8c4bc)
	door_feet.append([_map(d.position.x + d.size.x / 2.0, 0.0), d.position.y])
	openings += 1
	for r: Rect2 in lower:
		window(r, 0x6a6a62, GLASS, 1)
		grille(r, 0.07, HIERRO)
		box(r.position.x - 0.06, r.position.y - 0.046, -0.1, r.size.x + 0.12, 0.05, 0.15, 0xc8c4bc)
		openings += 1
	for r: Rect2 in upper:
		window(r, 0x6a6a62, GLASS, 1)
		box(r.position.x - 0.06, r.position.y - 0.046, -0.1, r.size.x + 0.12, 0.05, 0.15, 0xc8c4bc)
		openings += 1
	box(ln * 0.62, 2.55, 0.0, 0.8, 0.55, 0.25, 0xe8e8e4)                                 # an air conditioner
	box(ln * 0.62 + 0.1, 2.62, 0.25, 0.42, 0.42, 0.004, 0x9a9a98)
	# the band at the top with the name painted on it
	box(-0.03, OFFICE_H - BAND, 0.0, ln + 0.06, BAND - 0.06, 0.03, "franja")
	box(-0.05, OFFICE_H - 0.06, -0.3, ln + 0.1, 0.06, 0.39, 0xd8d4cc)                     # its coping
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Impact", "Arial Black", "DejaVu Sans", "sans-serif"])
	font.font_weight = 900
	var l := _text(NAME, Vector3(ln / 2.0, OFFICE_H - BAND / 2.0 - 0.02, 0.036), 96, ROJO, 0.0105)
	l.font = font
	l.double_sided = false
	sign_text = NAME
	home()
	for e: Array in [[O_W, O_BW], [O_BW, O_BE], [O_BE, O_E]]:
		var l2 := _frente(e[0], e[1], mid)
		masonry(0.0, l2, -1.5, OFFICE_H, [], [], "blanco", "blanco")
		home()
	flat(PackedVector2Array(outline), OFFICE_H - 0.35, 0x9a9890)
	tops["oficina"] = [mid, OFFICE_H]
	_prism(outline, -2.0, OFFICE_H)

# ---------------- the nave ----------------
func _nave() -> void:
	var outline: Array = [N_E, N_W, N_BW, N_BE]
	var mid := _centro(outline)
	var span := N_E.distance_to(N_W)
	var deep := N_E.distance_to(N_BE)
	var pitch := (NAVE_RIDGE - NAVE_EAVE) / (span / 2.0)
	var ln := _frente(N_W, N_E, mid)                 # (the gable: x from the east end, +z to the street, the nave at -z)
	var big := Rect2(7.6, _pie(9.9) + 0.005, 4.6, 4.2)
	var small := Rect2(12.6, _pie(13.05) + 0.005, 0.95, 2.1)
	masonry(0.0, ln, -1.5, NAVE_EAVE, [Rect2(big.position.x, big.position.y - 0.3, big.size.x, big.size.y + 0.3), Rect2(small.position.x, small.position.y - 0.3, small.size.x, small.size.y + 0.3)], [], "panel", "panel")
	tri(Vector3(0.0, NAVE_EAVE, 0.0), Vector3(ln, NAVE_EAVE, 0.0), Vector3(ln / 2.0, NAVE_RIDGE, 0.0), "panel", Vector3(0, 0, 1))
	_nervios(ln, pitch, [big, small])
	box(big.position.x, big.position.y, -2.5, big.size.x, big.size.y, 0.02, 0x16161a)      # the dark inside...
	for q in [[0.3, 0.0, 1.2, 1.6], [1.6, 0.0, 1.0, 2.3], [3.0, 0.0, 1.3, 1.1]]:            # ...pallets and stacks in it
		box(big.position.x + float(q[0]), big.position.y, -1.35, float(q[2]), float(q[3]), 1.0, 0x3a342c)
	for jx: float in [big.position.x - 0.03, big.end.x + 0.003]:                           # the doorway's sides and top, dark
		box(jx, big.position.y, -2.5, 0.027, big.size.y, 2.48, 0x16161a)
	box(big.position.x, big.end.y + 0.003, -2.5, big.size.x, 0.03, 2.48, 0x16161a)
	# the hidden saffron (the user, 6/12: «Sí, donde propones»): in the slot between the tall stack and the low one, a
	# hand behind their fronts. (The doorway is not walked into: the map's block of the nave stops you at its wall, so
	# the stacks stand at its mouth and the flower within reach from outside, game.gd's 1.26 m.)
	var sx := big.position.x + 2.8
	_saffron(Vector3(sx, _pie(sx) + 0.01, -0.5))
	box(small.position.x, small.position.y, -0.2, small.size.x, small.size.y, 0.03, 0xe8e8e4)  # the small door, white
	box(small.position.x + 0.78, small.position.y + 1.0, -0.17, 0.1, 0.03, 0.04, 0x9a9a9a)
	for rr: Rect2 in [big, small]:
		box(rr.position.x - 0.05, rr.position.y - 0.3, -0.2, rr.size.x + 0.1, 0.3, 0.26, 0xb8b6b0)
		door_feet.append([_map(rr.position.x + rr.size.x / 2.0, 0.0), rr.position.y])
		openings += 1
	# the back gable over the naves behind
	home()
	var lb := _frente(N_BW, N_BE, mid)
	masonry(0.0, lb, -1.5, NAVE_EAVE, [], [], "panel", "panel")
	tri(Vector3(0.0, NAVE_EAVE, 0.0), Vector3(lb, NAVE_EAVE, 0.0), Vector3(lb / 2.0, NAVE_RIDGE, 0.0), "panel", Vector3(0, 0, 1))
	home()
	for e: Array in [[N_E, N_BE], [N_W, N_BW]]:
		var l2 := _frente(e[0], e[1], mid)
		masonry(0.0, l2, -1.5, NAVE_EAVE, [], [], "panel", "panel")
		var x := 0.5
		while x < l2 - 0.3:
			box(x, 0.0, 0.0, 0.03, NAVE_EAVE, 0.02, 0xdadcdc)
			x += 1.0
		home()
	# the roof: two slopes of sheet with strips of skylights, its ends 0.3 over the gables, 0.2 over the sides
	face(N_E, N_W)
	var o := 0.3
	var side := 0.2
	for s: float in [0.0, 1.0]:
		var xe := -side if s == 0.0 else ln + side
		var ye := NAVE_EAVE - pitch * side
		var n := Vector3((-1.0 if s == 0.0 else 1.0) * pitch, 1.0, 0.0).normalized()
		quad(Vector3(xe, ye, o), Vector3(ln / 2.0, NAVE_RIDGE, o), Vector3(ln / 2.0, NAVE_RIDGE, -deep - o), Vector3(xe, ye, -deep - o), "chapa", n)
		quad(Vector3(xe, ye - 0.06, o), Vector3(ln / 2.0, NAVE_RIDGE - 0.06, o), Vector3(ln / 2.0, NAVE_RIDGE - 0.06, -deep - o), Vector3(xe, ye - 0.06, -deep - o), "chapa", -n)
		var k := 2.0
		while k < deep - 1.0:                                                               # the skylights
			var f0 := 0.25
			var f1 := 0.75
			var a0 := Vector3(lerpf(xe, ln / 2.0, f0), lerpf(ye, NAVE_RIDGE, f0) + 0.004, -k)
			var a1 := Vector3(lerpf(xe, ln / 2.0, f1), lerpf(ye, NAVE_RIDGE, f1) + 0.004, -k)
			quad(a0, a1, a1 + Vector3(0, 0, -1.2), a0 + Vector3(0, 0, -1.2), 0xc8d4d8, n)
			k += 3.5
	box(ln / 2.0 - 0.15, NAVE_RIDGE - 0.03, -deep - o, 0.3, 0.06, deep + 2.0 * o, 0xb8bab8)  # the ridge's cap
	home()
	tops["nave"] = [(N_E + N_W + N_BW + N_BE) / 4.0, NAVE_EAVE]
	_prism(outline, -2.0, NAVE_EAVE)

## the hidden saffron: a small flower in the frame being built (`at` over the level), its spot on the map. The game takes
## it within 1.26 m (game.gd).
func _saffron(at: Vector3) -> void:
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.22, 0), Vector3(0.025, 0.44, 0.025)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.09, 0.48, sin(k * 1.257) * 0.09), Vector3(0.085, 0.15, 0.085)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.54, 0), Vector3(0.04, 0.1, 0.04)))
	flower.position = at
	flower.position = _xf * at
	flower.scale = Vector3.ONE * 0.6
	add_child(flower)
	saffron_spot = _map(at.x, at.z)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "gaspar", "hidden": true})      # (hidden: Sistemas keeps count of these)

## the gable's ribs: an upright strip of panel every metre, round the doors
func _nervios(ln: float, pitch: float, cuts: Array) -> void:
	var x := 0.5
	while x < ln - 0.2:
		var hgt := NAVE_EAVE + pitch * minf(x, ln - x)
		var y0 := 0.0
		var skip := false
		for rr: Rect2 in cuts:
			if x > rr.position.x - 0.05 and x < rr.end.x + 0.05:
				y0 = rr.end.y + 0.05
				skip = true
		box(x, y0 if skip else _pie(x), 0.0, 0.03, hgt - (y0 if skip else _pie(x)) - 0.03, 0.02, 0xdadcdc)
		x += 1.0
