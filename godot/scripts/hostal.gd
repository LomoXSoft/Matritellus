extends "res://scripts/obra.gd"
## The old hostal on the Carretera Antigua, entering the town from the east (the user, 6 December 2026: «El de la
## chimenea para Pretil»; «no es que se llame CAMAS, es que ofrecía camas para dormir»): the place offered beds, and
## the word painted big on its front says so; it is not its name. House ate_10 of the map (Catastro 5090010, parts
## 1-3) and the porch before it (ate_10c), by hand:
##   - the old block of two floors, cream render: a tall ground floor, six windows above (three glazed with curtains,
##     two behind green blinds, one with its brown roller half down), each with a low iron rail at the sill; «CAMAS»
##     painted in outlined letters over them, a moulding, a parapet in three panels; a flat roof behind it;
##   - a low body along the whole front, under a lean-to of sheets: its doors and windows shut with brown wood;
##   - the porch: rusty corrugated sheets from that low body out over the street's wall, on thin posts; the wall of
##     brick with a lattice of cream concrete blocks, brick piers, a grey iron gate, two small «SE VENDE» boards on
##     it; two pollarded trunks before it; at its north end a timber pergola over a green wire fence;
##   - behind, part 3: a room of one floor; and in the notch of the back wall (part 1, «0 plantas») the old brick
##     chimney, some 18 m, its rings, its crown and a stork's nest on top (no stork).
## Sources: Street View 2024-11 (the captures in Pretil's notes, hostal_camas/), the orthophoto, the Catastro's parts.
## Heights from the front capture calibrated on the porch's wall and a car (camera 2.6 m): the block is some 9.3 m to
## its coping, the chimney's crown 18.5. No real name, logo or number.

const KEYS := ["ate_10", "ate_10c"]
# the block's outline on the map (ate_10): its front from F_S to F_N, its back round the chimney's notch
const F_N := Vector2(878.76, 185.11)
const F_S := Vector2(877.65, 201.63)
const B_SW := Vector2(862.22, 200.16)
const C1 := Vector2(862.15, 192.46)
const C2 := Vector2(865.39, 192.79)
const C3 := Vector2(865.55, 190.63)
const C4 := Vector2(862.13, 190.33)
const B_NW := Vector2(862.08, 185.27)
const P_K := Vector2(865.55, 185.237)       # where part 3 (one floor) meets the high block on the north side
# the porch's wall on the street (ate_10c's middle line), the neighbours' corners that close it
const W_S := Vector2(883.82, 201.0)
const W_N := Vector2(883.82, 185.4)
const A11 := Vector2(881.31, 201.88)        # ate_11's north-east corner
const M_C := Vector2(883.82, 181.75)        # the wire fence's corner
const A09 := Vector2(882.97, 181.72)        # ate_09's corner north of the porch
const CHIM := Vector2(863.84, 191.56)       # the chimney's axis (Catastro part 1)

const TOP := 9.3                # the block's coping
const MOULD := 8.6              # the moulding under the parapet
const ROOF_Y := 8.45            # the flat roof behind the parapet
const SILL := 5.6               # the upper windows
const WIN_W := 1.3
const WIN_H := 1.05
const UPPER := [2.21, 4.66, 7.15, 9.54, 12.17, 14.75]       # their middles from the south end
const CAMAS_AT := 8.31          # the word's middle from the south end...
const CAMAS_Y := 7.85           # ...its height...
const CAMAS_W := 3.05           # ...and how wide it is
const ANNEX_D := 1.9            # the low body before the front
const ANNEX_H := 4.83
const LEAN_HI := 5.16           # its lean-to against the front
const PORCH_HI := 3.8           # the porch's sheets against the low body...
const PORCH_FALL := 0.232       # ...falling this much a metre out
const BACK_H := 3.4             # part 3
const CHIM_TOP := 18.45         # the chimney's shaft
const BASE_HALF := 0.95
const BASE_H := 3.6
const LATTICE_LO := 1.07        # the street's wall: brick to here, the lattice to LATTICE_HI, a brick coping
const LATTICE_HI := 1.87
const COPING := 1.93
const PIER_H := 2.41
const PIERS := [[0.0, 0.36], [2.79, 3.15], [4.25, 4.61], [15.24, 15.6]]     # along the wall from its south end
const GATE := [3.15, 4.25]
const POSTS := [6.0, 9.05, 11.9]
const TRUNKS := [7.6, 12.2]
const BOARDS := [5.6, 13.6]

const HIERRO := 0x2a2622
const MADERA := 0x4a3020
const POSTIGO := 0x5a3a26
const MARRON := 0x6a4a30
const GLASS := 0x1f2a33
const VERDE := 0x4f7a45
const CORNISA := 0xd8d0be
const VERJA := 0x4a7a44

var fits := false
var openings := 0
var door_feet: Array = []           # [the door's middle on the map, its sill over the level]
var tops := {}                      # what stands where how high (self-test): name -> [map point, top over the level]
var sign_text := ""
var solar: Array = []                # the wall of the walled plot behind (tapia_solar.gd: one place for each run)
var kerbs := PackedFloat64Array()
var _u := Vector2.ZERO              # along the front, south to north
var _n := Vector2.ZERO              # out of it, to the road

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the block's cream render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.94, 0.86)), 0.1)
		"encalado":         # the low body's and the back's whitewash
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.99, 0.96)), 0.12)
		"ladrillo":         # the street's wall, as casas.gd's «brick_orange»
			var nm := Tex.pick("brick_orange")
			if nm != "":
				m = Tex.mat(nm, Color(1.18, 0.95, 0.78) if Tex.info(nm.get_slice("@", 0))["tint"] else Color.WHITE)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(1.18, 0.95, 0.78)
				m = bm
		"chimenea":         # the chimney's old brick, orange and pale with the weather (as in the captures)
			var nc := Tex.pick("brick_orange")
			if nc != "":
				m = _glow(Tex.mat(nc, Color(1.2, 0.9, 0.76) if Tex.info(nc.get_slice("@", 0))["tint"] else Color(1.04, 0.92, 0.86)), 0.05)
			else:
				m = Tex.mat("medieval_red_brick", Color(1.3, 1.08, 0.95))
		"celosia":          # the lattice's blocks, cream concrete
			m = _glow(Tex.mat("granular_concrete", Color(0.97, 0.91, 0.8)), 0.08)
		"solera":           # the porch's floor
			m = Tex.mat("granular_concrete", Color(0.8, 0.78, 0.74))
		"chapa_vieja", "uralita":       # corrugated sheets (casas.gd's), rusty over the porch, grey over the low body
			var um := StandardMaterial3D.new()
			var cs: Variant = load("res://scripts/casas.gd")
			um.albedo_texture = cs._uralita_tex()
			um.albedo_color = Color(0.92, 0.66, 0.5) if String(key) == "chapa_vieja" else Color(0.92, 0.92, 0.9)
			um.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			um.roughness = 1.0
			um.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = um
		"nido":             # the nest's sticks
			var nm1 := StandardMaterial3D.new()
			nm1.albedo_color = Color(0.46, 0.4, 0.32)
			nm1.roughness = 1.0
			m = nm1
		"nido_c":
			var nm2 := StandardMaterial3D.new()
			nm2.albedo_color = Color(0.6, 0.53, 0.43)
			nm2.roughness = 1.0
			m = nm2
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	build_exterior(world)
	if fits:
		finish_exterior()

func build_exterior(world) -> void:
	W = world
	var hd: Dictionary = {}
	var hc: Dictionary = {}
	for h in MapData.houses:
		match String(h["id"]):
			"ate_10":
				hd = h
			"ate_10c":
				hc = h
	if hd.is_empty() or hc.is_empty():
		push_warning("hostal.gd: no house ate_10 / ate_10c in the map")
		return
	var found := 0
	for q: Vector2 in [F_N, F_S, B_SW, C1, C2, C3, C4, B_NW, Vector2(883.44, 201.0), Vector2(884.2, 185.4)]:
		for hh: Dictionary in [hd, hc]:
			for pc in hh["pieces"]:
				var raw: Array = pc["ring"]
				for i in range(0, raw.size(), 2):
					if Vector2(float(raw[i]), float(raw[i + 1])).distance_to(q) < 0.08:
						found += 1
	fits = found >= 10
	if not fits:
		push_warning("hostal.gd: the map's outlines of ate_10 / ate_10c are not the expected ones")
		return
	_u = (F_N - F_S).normalized()
	_n = Vector2(-_u.y, _u.x)
	var g := 0.0
	for t in range(5):
		g += MapData.height(F_S.lerp(F_N, t / 4.0)) / 5.0
	level = g + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	_bloque()
	_trasera()
	_anexo()
	_porche()
	_tapia()
	_chimenea()
	home()
	_commit()

func finish_exterior() -> void:
	# the wall round the walled plot behind, along the Calle de Santa Ana (the user, 7/12: «faltaría el muro de ladrillo
	# que lo rodea»): places of their own, turned along each run (tapia_solar.gd)
	solar = load("res://scripts/tapia_solar.gd").levantar(W, kerbs)

# ---------------- shared ----------------
## a front from a to b with +z out towards `out`; returns its length
func _cara(a: Vector2, b: Vector2, out: Vector2) -> float:
	var d := (b - a).normalized()
	if Vector2(-d.y, d.x).dot(out) < 0.0:
		return face(b, a)
	return face(a, b)

## the ground at a front's x (0.3 m out), over the level
func _pie(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.3)
	return MapData.foot(Vector2(p.x, p.z)) - level

func _map(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

## the front's own frame on the map: s along it from its south end, d out of it
func _fp(s: float, d: float) -> Vector2:
	return F_S + _u * s + _n * d

## the porch's sheets over a spot of the map, over the level (one plane)
func _porch_y(p: Vector2) -> float:
	return PORCH_HI - PORCH_FALL * ((p - F_S).dot(_n) - ANNEX_D)

## a piece of floor on the ground, its four corners on the map, `lift` over the ground (normal up)
func _pave(a: Vector2, b: Vector2, c: Vector2, d: Vector2, lift: float, key) -> void:
	var pts := [a, b, c, d]
	if (b - a).cross(d - a) > 0.0:
		pts = [a, d, c, b]
	var v3: Array = []
	for q: Vector2 in pts:
		v3.append(Vector3(q.x, MapData.height(q) - level + lift, q.y))
	quad(v3[0], v3[1], v3[2], v3[3], key, Vector3.UP)

## a plain wall of the block or the back with a few windows (Rect2s); its coping `drop` under the top
func _muro(ln: float, y0: float, top: float, holes: Array, key, drop: float, low: Array = []) -> void:
	masonry(0.0, ln, y0, top, holes + low, [], key, key)
	for r: Rect2 in holes + low:
		window(r, MARRON, GLASS, 1)
		box(r.position.x - 0.06, r.position.y - 0.06, -0.06, r.size.x + 0.12, 0.064, 0.2, CORNISA)      # (clear of the grille's foot)
		if r in low:
			grille(r, 0.07, HIERRO)
		openings += 1
	box(-0.04, top - 0.06 - drop, -0.3, ln + 0.08, 0.06, 0.36, CORNISA)

# ---------------- the block ----------------
func sign_font(weight: int) -> SystemFont:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Arial Black", "Impact", "DejaVu Sans", "sans-serif"] if weight == 900 else ["Arial", "DejaVu Sans", "sans-serif"])
	font.font_weight = weight
	return font

func _bloque() -> void:
	var ln := _cara(F_S, F_N, _n)                   # (x from the south end, +z out to the road)
	var holes: Array = []
	for c: float in UPPER:
		holes.append(Rect2(c - WIN_W / 2.0, SILL, WIN_W, WIN_H))
	masonry(0.0, ln, LEAN_HI - 0.6, TOP, holes, [], "revoco", "revoco")
	for i in range(holes.size()):
		_ventana_alta(holes[i], ["cristal", "cristal", "cristal", "verde", "verde", "persiana"][i])
	# «CAMAS», painted in outlined letters
	var font := sign_font(900)
	var px := 128
	var wide: float = font.get_string_size("CAMAS", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var l := _text("CAMAS", Vector3(CAMAS_AT, CAMAS_Y, 0.012), px, 0xe0d9c8, CAMAS_W / maxf(wide, 1.0))
	l.font = font
	l.outline_size = 14
	l.outline_modulate = Parts.col(0x847e74)
	l.shaded = true
	l.double_sided = false
	sign_text = l.text
	# the moulding, the parapet's pilasters, the coping
	box(-0.04, MOULD - 0.05, 0.0, ln + 0.08, 0.1, 0.06, "revoco")
	for x0: float in [0.0, ln / 3.0 - 0.15, 2.0 * ln / 3.0 - 0.15, ln - 0.3]:
		box(x0, MOULD + 0.05, 0.0, 0.3, TOP - MOULD - 0.11, 0.035, "revoco")
	box(-0.05, TOP - 0.06, -0.3, ln + 0.1, 0.06, 0.36, CORNISA)
	home()
	# the south side: ate_11 stands against its first seven metres; beyond it two windows up and one barred below
	var ls := _cara(B_SW, F_S, Vector2(0, 1))       # (x from the back corner)
	var side: Array = [Rect2(3.6 - 0.55, SILL, 1.1, WIN_H), Rect2(6.4 - 0.55, SILL, 1.1, WIN_H)]
	_muro(ls, -1.5, TOP, side, "revoco", 0.004, [Rect2(5.0 - 0.45, 1.4, 0.9, 1.0)])
	home()
	# the back on the solar: two windows up, one barred below
	var lw := _cara(B_SW, C1, Vector2(-1, 0))
	_muro(lw, -1.5, TOP, [Rect2(2.4 - 0.5, SILL, 1.0, WIN_H), Rect2(5.4 - 0.5, SILL, 1.0, WIN_H)], "revoco", 0.008, [Rect2(3.9 - 0.45, 1.5, 0.9, 1.0)])
	home()
	# the notch round the chimney, and the side over part 3: plain
	# (each coping a few mm under its neighbours' at the corners: front 0, south 4, west 8, notch 12 / 4 / 8, north 16)
	for e: Array in [[C1, C2, Vector2(0, -1), -1.5, 0.012], [C2, C3, Vector2(-1, 0), -1.5, 0.004], [C3, P_K, Vector2(-1, 0), BACK_H - 0.3, 0.008]]:
		var le := _cara(e[0], e[1], e[2])
		_muro(le, float(e[3]), TOP, [], "revoco", float(e[4]))
		home()
	# the north side over ate_09: two small windows
	var lnn := _cara(P_K, F_N, Vector2(0, -1))
	_muro(lnn, -1.5, TOP, [Rect2(4.0 - 0.45, SILL + 0.1, 0.9, 0.9), Rect2(8.5 - 0.45, SILL + 0.1, 0.9, 0.9)], "revoco", 0.016)
	home()
	# the flat roof behind the parapet, the parapet's inside, a vent
	var outline: Array = [F_N, F_S, B_SW, C1, C2, C3, P_K]
	flat(PackedVector2Array(outline), ROOF_Y, 0xa8a196)
	for i in range(outline.size()):
		var a: Vector2 = outline[i]
		var b: Vector2 = outline[(i + 1) % outline.size()]
		var lp := face(a, b)                    # (+z in, over the roof: the outline runs that way round)
		if lp > 0.8:
			box(0.3, ROOF_Y, 0.26, lp - 0.6, TOP - 0.065 - ROOF_Y, 0.02, "revoco")      # (1 cm inside the coping's back)
		home()
	drum(Vector3(868.0, ROOF_Y, 188.5), 0.07, 0.07, 1.25, 0x8a8a88, 10)
	drum(Vector3(868.0, ROOF_Y + 1.25, 188.5), 0.13, 0.05, 0.12, 0x8a8a88, 10)
	tops["bloque"] = [Vector2(871.0, 193.5), TOP]
	_prism(outline, -2.0, TOP)

## an upper window: brown frame; curtains, green blinds or a brown roller half down; the low iron rail at its sill
func _ventana_alta(r: Rect2, how: String) -> void:
	var a := r.position
	var b := r.end
	window(r, 0x3f6a3a if how == "verde" else MARRON, GLASS, 1)
	match how:
		"cristal":
			for x0: float in [a.x + 0.07, b.x - 0.07 - 0.24]:
				box(x0, a.y + 0.07, -0.299, 0.24, r.size.y - 0.14, 0.006, 0xe9e4d8)
		"verde", "persiana":
			var hh: float = r.size.y - 0.14 if how == "verde" else (r.size.y - 0.14) * 0.55
			var col: int = VERDE if how == "verde" else 0x7a5a3a
			box(a.x + 0.07, b.y - 0.07 - hh, -0.235, r.size.x - 0.14, hh, 0.02, col)
			var y := b.y - 0.07 - hh + 0.06
			while y < b.y - 0.1:
				box(a.x + 0.07, y, -0.215, r.size.x - 0.14, 0.012, 0.004, 0x3c5f35 if how == "verde" else 0x5e4228)
				y += 0.07
	box(a.x - 0.1, a.y - 0.056, -0.06, r.size.x + 0.2, 0.06, 0.24, CORNISA)       # the sill, 4 mm over the hole's floor
	var n := int((r.size.x + 0.1) / 0.1)
	for k in range(n + 1):
		box(a.x - 0.05 + k * (r.size.x + 0.1) / n - 0.007, a.y + 0.004, 0.14, 0.014, 0.33, 0.014, HIERRO)
	box(a.x - 0.06, a.y + 0.334, 0.13, r.size.x + 0.12, 0.025, 0.04, HIERRO)
	for x0: float in [a.x - 0.06, b.x + 0.04]:
		box(x0, a.y + 0.334, 0.0, 0.02, 0.025, 0.13, HIERRO)
	openings += 1

# ---------------- part 3, behind ----------------
func _trasera() -> void:
	var pts: Array = [P_K, C3, C4, B_NW]
	var k := 0
	for e: Array in [[C3, C4, Vector2(0, 1)], [C4, B_NW, Vector2(-1, 0)], [B_NW, P_K, Vector2(0, -1)]]:
		var le := _cara(e[0], e[1], e[2])
		_muro(le, -1.5, BACK_H, [], "encalado", 0.004 * k)
		k += 1
		home()
	flat(PackedVector2Array(pts), BACK_H - 0.25, 0x9a948a)
	tops["trasera"] = [(P_K + C3 + C4 + B_NW) / 4.0, BACK_H]
	_prism(pts, -2.0, BACK_H)

# ---------------- the low body before the front ----------------
func _anexo() -> void:
	var lf := F_S.distance_to(F_N)
	var a_s := _fp(0.0, ANNEX_D)
	var a_n := _fp(lf, ANNEX_D)
	var ln := _cara(a_s, a_n, _n)                   # (x from the south end)
	var ops := [[1.9, 3.0, "p"], [4.4, 5.4, "v"], [7.0, 8.2, "p"], [9.8, 10.8, "v"], [11.8, 12.8, "p"], [14.2, 15.2, "v"]]
	var holes: Array = []
	var rects: Array = []
	for q: Array in ops:
		var x0: float = q[0]
		var x1: float = q[1]
		if String(q[2]) == "p":
			var y0 := _pie((x0 + x1) / 2.0) + 0.005
			var r := Rect2(x0, y0, x1 - x0, 2.5 - y0)
			rects.append([r, "p"])
			holes.append(Rect2(r.position.x, r.position.y - 0.3, r.size.x, r.size.y + 0.3))
		else:
			var r := Rect2(x0, 0.95, x1 - x0, 1.35)
			rects.append([r, "v"])
			holes.append(r)
	masonry(0.0, ln, -1.5, ANNEX_H, holes, [], "encalado", "encalado")
	# a grey foot between the doors, and the render fallen in patches over the porch's sheets
	var xs := [0.0]
	for rq: Array in rects:
		if String(rq[1]) == "p":
			xs.append((rq[0] as Rect2).position.x - 0.004)
			xs.append((rq[0] as Rect2).end.x + 0.004)
	xs.append(ln)
	for i in range(0, xs.size(), 2):
		var x0: float = xs[i]
		var x1: float = xs[i + 1]
		var g0 := minf(_pie(x0), _pie(x1)) - 0.3
		box(x0, g0, 0.0, x1 - x0, 0.5 - g0, 0.025, 0xb8b2a6)
	for p: Array in [[0.4, 4.0, 1.6, 0.5], [6.0, 4.1, 2.2, 0.45], [12.5, 3.95, 1.4, 0.6]]:
		box(float(p[0]), float(p[1]), 0.0, float(p[2]), float(p[3]), 0.004, 0xa8a49a)
	for rq: Array in rects:
		var r: Rect2 = rq[0]
		if String(rq[1]) == "p":
			box(r.position.x, r.position.y, -0.2, r.size.x, r.size.y, 0.03, MADERA)           # an old door of planks
			var x := r.position.x + 0.12
			while x < r.end.x - 0.05:
				box(x, r.position.y + 0.004, -0.172, 0.02, r.size.y - 0.008, 0.004, 0x3a2416)
				x += 0.15
			box(r.position.x - 0.05, r.position.y - 0.3, -0.2, r.size.x + 0.1, 0.3, 0.26, 0xb8b2a6)   # its step
			door_feet.append([_map(r.position.x + r.size.x / 2.0, 0.0), r.position.y])
		else:
			box(r.position.x, r.position.y, -0.3, r.size.x, r.size.y, 0.02, 0x1a1612)             # (dark behind them)
			for s: int in [0, 1]:                                                                 # two shutters, shut
				box(r.position.x + s * r.size.x / 2.0 + 0.004, r.position.y, -0.12, r.size.x / 2.0 - 0.008, r.size.y, 0.03, POSTIGO)
				box(r.position.x + s * r.size.x / 2.0 + 0.06, r.position.y + 0.06, -0.09, r.size.x / 2.0 - 0.12, r.size.y - 0.12, 0.006, 0x4a2e1e)
			box(r.position.x - 0.06, r.position.y - 0.056, -0.06, r.size.x + 0.12, 0.06, 0.2, 0xb8b2a6)
		openings += 1
	home()
	# its north end, up to the lean-to
	var le := _cara(a_n, F_N, Vector2(0, -1))       # (x from the low body's front to the block)
	masonry(0.0, le, -1.5, ANNEX_H, [], [], "encalado", "encalado")
	tri(Vector3(0.0, ANNEX_H, 0.0), Vector3(le, ANNEX_H, 0.0), Vector3(le, LEAN_HI - 0.02, 0.0), "encalado", Vector3(0, 0, 1))
	home()
	# the lean-to of grey sheets
	var lfr := face(F_S, F_N)
	var fall := (LEAN_HI - (ANNEX_H + 0.01)) / ANNEX_D
	var y_out := ANNEX_H + 0.01 - fall * 0.2
	roof([Vector3(0.0, LEAN_HI, 0.0), Vector3(lfr, LEAN_HI, 0.0), Vector3(lfr + 0.05, y_out, ANNEX_D + 0.2), Vector3(0.0, y_out, ANNEX_D + 0.2)], "uralita")
	home()
	tops["anexo"] = [_fp(lf / 2.0, ANNEX_D / 2.0), ANNEX_H]
	_prism([F_S, F_N, a_n, a_s], -2.0, ANNEX_H)

# ---------------- the porch ----------------
func _porche() -> void:
	home()
	var lf := F_S.distance_to(F_N)
	var e_s := Vector2(884.12, 201.55)
	var e_n := Vector2(884.12, 185.25)
	var corners: Array = [_fp(0.0, ANNEX_D), _fp(lf, ANNEX_D), e_n, e_s]
	var v3: Array = []
	for p: Vector2 in corners:
		v3.append(Vector3(p.x, _porch_y(p), p.y))
	roof(v3, "chapa_vieja")
	# its rafters down the slope and the beam over the wall
	for k in range(7):
		var s := 1.2 + k * 2.4
		var a := _fp(s, ANNEX_D + 0.05)
		var b := Vector2(884.05, a.y)
		bar(Vector3(a.x, _porch_y(a) - 0.07, a.y), Vector3(b.x, _porch_y(b) - 0.07, b.y), 0.07, 0.1, 0x3a2a20)
	var ba := Vector2(883.62, 201.45)
	var bb := Vector2(883.62, 182.0)
	bar(Vector3(ba.x, _porch_y(ba) - 0.18, ba.y), Vector3(bb.x, _porch_y(bb) - 0.18, bb.y), 0.1, 0.12, 0x3a2a20)
	# the pergola north of it, over the wire fence: rafters only
	for z: float in [184.6, 183.85, 183.1, 182.35]:
		var a := Vector2(880.9, z)
		var b := Vector2(884.1, z)
		bar(Vector3(a.x, _porch_y(a) - 0.05, a.y), Vector3(b.x, _porch_y(b) - 0.05, b.y), 0.08, 0.1, 0x6a3a2a)
	var pa := Vector2(880.95, 185.2)
	var pb := Vector2(880.95, 182.0)
	bar(Vector3(pa.x, _porch_y(pa) - 0.16, pa.y), Vector3(pb.x, _porch_y(pb) - 0.16, pb.y), 0.1, 0.12, 0x6a3a2a)
	for p: Vector2 in [Vector2(880.95, 182.05), Vector2(883.62, 182.05)]:
		var g := MapData.foot(p) - level
		box(p.x - 0.06, g - 0.1, p.y - 0.06, 0.12, _porch_y(p) - 0.22 - g + 0.1, 0.12, 0x6a3a2a)
	# the floor of concrete, from the low body to the wall
	var n := 8
	for i in range(n):
		var s0 := lf * i / n
		var s1 := lf * (i + 1) / n
		var a0 := _fp(s0, ANNEX_D + 0.01)
		var a1 := _fp(s1, ANNEX_D + 0.01)
		var w0 := Vector2(883.69, a0.y)
		var w1 := Vector2(883.69, a1.y)
		var m0 := a0.lerp(w0, 0.5)
		var m1 := a1.lerp(w1, 0.5)
		_pave(a0, a1, m1, m0, 0.03, "solera")
		_pave(m0, m1, w1, w0, 0.03, "solera")

# ---------------- the wall on the street ----------------
func _tapia() -> void:
	var ln := face(W_S, W_N)                        # (x from its south end, +z out to the road)
	for rn: Array in [[0.36, 2.79], [4.61, 15.24]]:
		var a: float = rn[0]
		var b: float = rn[1]
		var g := minf(_pie(a), _pie(b)) - 0.3
		box(a, g, -0.12, b - a, LATTICE_LO - g, 0.24, "ladrillo")
		box(a, LATTICE_HI, -0.13, b - a, COPING - LATTICE_HI, 0.26, "ladrillo")
		_celosia(a, b)
	for pr: Array in PIERS:
		var a: float = pr[0]
		var b: float = pr[1]
		var g := minf(_pie(a), _pie(b)) - 0.3
		box(a, g, -0.18, b - a, PIER_H - g, 0.36, "ladrillo")
		box(a - 0.03, PIER_H, -0.21, b - a + 0.06, 0.05, 0.42, "ladrillo")
	_cancela()
	# two «SE VENDE» boards tied to the lattice
	var font := sign_font(800)
	for s: float in BOARDS:
		box(s - 0.21, 1.33, 0.053, 0.42, 0.3, 0.01, 0xf4f2ec)
		var t := _text("SE VENDE", Vector3(s, 1.48, 0.066), 48, 0xc02a1e, 0.0011)
		t.font = font
		t.shaded = true
		t.double_sided = false
	# the thin posts of the sheets, behind the wall
	for s: float in POSTS:
		var p := _map(s, -0.2)
		var g := MapData.foot(p) - level
		box(s - 0.03, g - 0.1, -0.23, 0.06, _porch_y(p) - 0.24 - g + 0.1, 0.06, 0x3a3a3c)
	# two pollarded trunks before it
	for s: float in TRUNKS:
		var p := _map(s, 0.8)
		var g := MapData.foot(p) - level
		var hh := 2.5 if s < 10.0 else 3.0
		drum(Vector3(s, g - 0.1, 0.8), 0.14, 0.1, hh + 0.1, 0x7d6e5c, 9)
		ball(Vector3(s, g + hh, 0.8), 0.15, 0x6e604f, 0.8, 8, 5)
		for k in range(3):
			var ang := 0.7 + k * 2.1
			bar(Vector3(s, g + hh - 0.05, 0.8), Vector3(s + cos(ang) * 0.35, g + hh + 0.3, 0.8 + sin(ang) * 0.35), 0.05, 0.05, 0x7d6e5c)
		solid(Vector3(p.x, g + 1.4, p.y), Vector3(0.3, 2.8, 0.3))
	home()
	# the south end, to ate_11's corner: brick to the coping
	var le := face(A11, W_S)                        # (+z out to the south)
	var g2 := minf(_pie(0.0), _pie(le)) - 0.3
	box(0.0, g2, -0.12, le - 0.18, COPING - g2, 0.24, "ladrillo")
	var sp: Array = [_map(0.0, -0.13), _map(le - 0.18, -0.13), _map(le - 0.18, 0.13), _map(0.0, 0.13)]
	_prism(sp, g2, COPING + 0.5)
	home()
	# the green wire fence north of it, to ate_09's corner
	_verja(W_N, M_C)
	_verja(M_C, A09)

## the porch's gate, grey iron bars over a plate
func _cancela() -> void:
	var a: float = GATE[0] + 0.02
	var b: float = GATE[1] - 0.02
	var g := _pie((a + b) / 2.0) + 0.03
	var col := 0x7a7c80
	for x0: float in [a, b - 0.04]:
		box(x0, g, -0.02, 0.04, 1.86 - g, 0.04, col)
	for yy: float in [g + 0.02, 0.9, 1.82]:
		box(a + 0.04, yy, -0.015, b - a - 0.08, 0.04, 0.03, col)
	box(a + 0.04, 0.94, -0.006, b - a - 0.08, 0.3, 0.012, col)
	var x := a + 0.13
	while x < b - 0.08:
		box(x - 0.009, g + 0.06, -0.009, 0.018, 1.76 - g, 0.018, col)
		x += 0.1
	box(b - 0.12, 1.1, 0.015, 0.08, 0.04, 0.03, HIERRO)          # the latch

## the lattice of cream concrete blocks between the brick and the coping, from a to b along the wall
func _celosia(a: float, b: float) -> void:
	var n := maxi(1, int(round((b - a) / 0.2)))
	var cw := (b - a) / n
	var rows := 4
	var rh := (LATTICE_HI - LATTICE_LO) / rows
	for k in range(1, n):
		box(a + k * cw - 0.02, LATTICE_LO, -0.05, 0.04, LATTICE_HI - LATTICE_LO, 0.1, "celosia")
	for j in range(1, rows):
		box(a, LATTICE_LO + j * rh - 0.02, -0.045, b - a, 0.04, 0.09, "celosia")
	for j in range(rows):
		for k in range(n):
			var c := Vector3(a + (k + 0.5) * cw, LATTICE_LO + (j + 0.5) * rh, 0.0)
			tbox(Transform3D(Basis(Vector3(0, 0, 1), PI / 4.0), c).scaled_local(Vector3(0.125, 0.125, 0.06)), "celosia")

## a green wire fence from a to b (+z either way): posts, rails, wires
func _verja(a: Vector2, b: Vector2) -> void:
	var ln := face(a, b)
	var g := minf(_pie(0.0), _pie(ln)) - 0.1
	var hi := 1.85
	var np := maxi(1, int(ceil(ln / 1.8)))
	for k in range(np + 1):
		box(k * ln / np - 0.025, g, -0.025, 0.05, hi - g + 0.05, 0.05, VERJA)
	for yy: float in [0.08, hi - 0.03]:
		box(0.0, yy, -0.012, ln, 0.025, 0.024, VERJA)
	var x := 0.1
	while x < ln - 0.05:
		box(x - 0.004, 0.08, -0.004, 0.008, hi - 0.1, 0.008, VERJA)
		x += 0.1
	var y := 0.2
	while y < hi - 0.08:
		box(0.0, y - 0.004, 0.006, ln, 0.008, 0.008, VERJA)
		y += 0.12
	_prism([_map(0.0, -0.06), _map(ln, -0.06), _map(ln, 0.06), _map(0.0, 0.06)], g, hi + 0.3)
	home()

# ---------------- the chimney ----------------
func _chimenea() -> void:
	home()
	var foot := MapData.height(CHIM) - level
	var cx := CHIM.x
	var cz := CHIM.y
	box(cx - BASE_HALF, foot - 0.5, cz - BASE_HALF, 2.0 * BASE_HALF, BASE_H - foot + 0.5, 2.0 * BASE_HALF, "chimenea")
	box(cx - BASE_HALF - 0.08, BASE_H, cz - BASE_HALF - 0.08, 2.0 * BASE_HALF + 0.16, 0.16, 2.0 * BASE_HALF + 0.16, "chimenea")
	var r0 := 0.92
	var r1 := 0.72
	var y0 := BASE_H + 0.16
	drum(Vector3(cx, y0, cz), r0, r1, CHIM_TOP - y0, "chimenea", 20)
	for hy: float in [7.9, 10.9, 13.9, 17.0]:                  # its rings
		var rr := lerpf(r0, r1, (hy - y0) / (CHIM_TOP - y0)) + 0.05
		drum(Vector3(cx, hy, cz), rr, rr, 0.18, "chimenea", 20)
	drum(Vector3(cx, CHIM_TOP, cz), r1, 0.86, 0.22, "chimenea", 20)      # the crown
	drum(Vector3(cx, CHIM_TOP + 0.22, cz), 0.86, 0.86, 0.12, "chimenea", 20)
	# the stork's nest (no stork)
	var ny := CHIM_TOP + 0.34
	drum(Vector3(cx, ny, cz), 0.82, 1.18, 0.7, "nido", 16)
	drum(Vector3(cx, ny + 0.7, cz), 1.18, 0.95, 0.24, "nido_c", 16)
	drum(Vector3(cx, ny + 0.953, cz), 0.55, 0.55, 0.01, 0x4a3c2c, 12)
	for k in range(14):
		var ang := 0.2 + k * 0.449
		var hy := ny + 0.1 + 0.11 * (k % 5)
		bar(Vector3(cx + cos(ang) * 0.7, hy, cz + sin(ang) * 0.7), Vector3(cx + cos(ang + 0.3) * 1.45, hy + 0.12 * ((k % 3) - 1), cz + sin(ang + 0.3) * 1.45), 0.04, 0.04, "nido_c")
	tops["chimenea"] = [CHIM, CHIM_TOP]
	var pts: Array = []
	for k in range(8):
		var ang := TAU * k / 8.0
		pts.append(Vector3(cx + cos(ang) * 0.95, foot - 0.5, cz + sin(ang) * 0.95))
		pts.append(Vector3(cx + cos(ang) * r1, CHIM_TOP, cz + sin(ang) * r1))
	_hull(pts)
	_prism([Vector2(cx - BASE_HALF, cz - BASE_HALF), Vector2(cx + BASE_HALF, cz - BASE_HALF), Vector2(cx + BASE_HALF, cz + BASE_HALF), Vector2(cx - BASE_HALF, cz + BASE_HALF)], foot - 0.5, BASE_H + 0.16)
