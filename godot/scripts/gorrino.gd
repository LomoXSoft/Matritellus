extends Node3D
## Un gorrino del epílogo (guion/fable/epilogo.md, apartados 8 y 9): Chris P. Beacon (cual 0) y Bamboleos (cual 1), con
## cuatro tamaños de lustre (0 flaco ... 3 gordo).
##
##     var g = preload("res://scripts/gorrino.gd").new()
##     padre.add_child(g)
##     g.build(0, 0)               # Chris P. Beacon, flaco
##     g.set_lustre(2)             # engorda en el sitio; la animación sigue
##     g.velocidad = 0.45          # m/s a los que lo mueves: el paso va a juego y las pezuñas no patinan
##     g.anim("anda")              # "quieto", "anda", "mastica" (en pie), "come" (la cabeza al suelo, masticando)
##     g.comida = 0.15             # a qué altura del suelo está lo que come (una pila); 0 de serie
##     g.billete(true)             # medio billete de quinientos en la boca; false lo quita
##
## Mira hacia +Z y pisa en y = 0. Mide con largo(), ancho() y alto(); morro() es dónde cae el hocico al comer, en metros
## por delante de su centro: depende de `comida`. Se hace por código, sin archivos: una sola malla con esqueleto, una sola llamada de dibujo
## (dos con el billete). Las mallas y los materiales se guardan y se comparten: volver a un lustre no cuesta nada.
## No se mueve solo ni sabe nada del juego: por dónde anda, la confianza y los textos son de quien lo use.
## La malla del billete (`billete_malla`) y su material (`billete_material`) sirven también para el marco de la casa.

const CHRIS := 0
const BAMBOLEOS := 1
const ANIMS := ["quieto", "anda", "mastica", "come"]

# cuánto llena cada lustre entre la tabla flaca y la gorda; Bamboleos va siempre un poco por delante
const LLENO := [[0.0, 0.32, 0.64, 0.94], [0.10, 0.44, 0.78, 1.12]]

# el cuerpo por secciones: z, centro y, medio ancho, arriba, abajo
const FLACO := [
	[-0.38, 0.475, 0.128, 0.128, 0.150], [-0.22, 0.480, 0.106, 0.124, 0.098], [-0.02, 0.480, 0.124, 0.134, 0.140],
	[0.16, 0.478, 0.138, 0.144, 0.172], [0.28, 0.480, 0.128, 0.142, 0.156], [0.40, 0.490, 0.104, 0.118, 0.126]]
const GORDO := [
	[-0.38, 0.480, 0.240, 0.196, 0.245], [-0.22, 0.480, 0.292, 0.234, 0.318], [-0.02, 0.480, 0.308, 0.242, 0.342],
	[0.16, 0.482, 0.286, 0.234, 0.312], [0.28, 0.488, 0.240, 0.208, 0.262], [0.40, 0.496, 0.196, 0.176, 0.214]]
# la cabeza, desde su articulación: lo mismo
const CARA_FLACA := [
	[-0.12, 0.000, 0.085, 0.085, 0.085], [-0.02, 0.006, 0.122, 0.118, 0.112], [0.08, 0.004, 0.126, 0.116, 0.108],
	[0.17, -0.014, 0.102, 0.082, 0.084], [0.25, -0.032, 0.074, 0.052, 0.054], [0.32, -0.036, 0.066, 0.050, 0.046],
	[0.365, -0.034, 0.074, 0.066, 0.056]]
const CARA_GORDA := [
	[-0.12, 0.000, 0.120, 0.105, 0.130], [-0.02, 0.000, 0.172, 0.138, 0.172], [0.08, -0.004, 0.180, 0.132, 0.162],
	[0.17, -0.016, 0.134, 0.094, 0.108], [0.25, -0.032, 0.088, 0.060, 0.062], [0.32, -0.036, 0.074, 0.054, 0.050],
	[0.365, -0.034, 0.082, 0.072, 0.060]]

const CUELLO := Vector3(0, 0.505, 0.36)         # la articulación de la cabeza
const RODILLA := 0.165
const CADERA := 0.36
const PATA_Z := [0.235, 0.235, -0.315, -0.315]
const LADO := [1.0, -1.0, 1.0, -1.0]            # +X es su izquierda
const FASE := [0.25, 0.75, 0.0, 0.5]            # el paso de un gorrino: trasera, delantera del mismo lado, y las otras dos
const APOYO := 0.62                             # la parte del paso que la pezuña pasa en el suelo

enum {RAIZ, CUERPO, PECHO, PANZA, CABEZA, QUIJADA, OREJA_I, OREJA_D, OJO_I, OJO_D, RABO, MUSLO, CANA = 15, HUESOS = 19}

static var _hechas := {}        # "cual|lustre" -> {malla, sitios}
static var _mates := {}
static var _billete_mat: StandardMaterial3D = null
static var _billete_mallas := {}

var cual := CHRIS
var lustre := 0
var velocidad := 0.45
var comida := 0.0:
	set(y):
		comida = clampf(y, 0.0, 0.35)
		_tope = _cuanto_baja(comida + (0.035 if comida > 0.0 else 0.0))
var _tope := 1.0                # cuánto agacha la cabeza para llegar a ella: 1, hasta el suelo
var haciendo := "quieto"
var esqueleto: Skeleton3D
var malla: MeshInstance3D
var _nota: MeshInstance3D = null
var _sitios: Array = []         # dónde está cada articulación, en el sistema del gorrino
var _t := 0.0
var _paso := 0.0
var _w := {"anda": 0.0, "mastica": 0.0, "come": 0.0}
var _pestaneo := 1.5
var _oreja := 2.0
var _azar := RandomNumberGenerator.new()

# ---------------------------------------------------------------- lo que se usa desde fuera

func build(quien: int, cuanto: int) -> Node3D:
	cual = clampi(quien, 0, 1)
	name = "ChrisPBeacon" if cual == CHRIS else "Bamboleos"
	_azar.seed = 71 + cual * 13
	_t = cual * 1.7                             # que no respiren a la vez
	if esqueleto == null:
		esqueleto = Skeleton3D.new()
		esqueleto.name = "Esqueleto"
		add_child(esqueleto)
		for b in range(HUESOS):
			esqueleto.add_bone("h%d" % b)
		for b in range(1, HUESOS):
			esqueleto.set_bone_parent(b, _padre(b))
		malla = MeshInstance3D.new()
		malla.name = "Malla"
		esqueleto.add_child(malla)
		malla.skeleton = NodePath("..")
	set_lustre(cuanto)
	return self

func set_lustre(n: int) -> void:
	lustre = clampi(n, 0, 3)
	var h: Dictionary = _hacer(cual, lustre)
	_sitios = h.sitios
	for b in range(HUESOS):
		var p: int = _padre(b)
		var at: Vector3 = _sitios[b] - (_sitios[p] if p >= 0 else Vector3.ZERO)
		esqueleto.set_bone_rest(b, Transform3D(Basis.IDENTITY, at))
	esqueleto.reset_bone_poses()
	malla.mesh = h.malla
	malla.material_override = _mate(lustre)
	malla.skin = esqueleto.create_skin_from_rest_transforms()
	malla.custom_aabb = AABB(Vector3(-0.5, -0.05, -0.8), Vector3(1.0, 1.0, 1.8))
	if _nota != null:
		_nota.position = _boca()
	_posar(0.0)

func anim(cual_anim: String) -> void:
	if ANIMS.has(cual_anim):
		haciendo = cual_anim

func billete(si: bool) -> void:
	if si == tiene_billete():
		return
	if not si:
		_nota.get_parent().queue_free()
		_nota = null
		return
	var hueso := BoneAttachment3D.new()
	hueso.name = "Boca"
	esqueleto.add_child(hueso)
	hueso.bone_name = "h%d" % QUIJADA
	_nota = MeshInstance3D.new()
	_nota.name = "MedioBillete"
	_nota.mesh = billete_malla(0.17, true)
	_nota.material_override = billete_material()
	_nota.position = _boca()
	_nota.rotation = Vector3(0.42, 0.28, 0.10)
	hueso.add_child(_nota)

func tiene_billete() -> bool:
	return _nota != null

## dónde queda el hocico (hacia delante, alto) con la cabeza agachada `k`: los mismos giros que _posar
static func _hocico(k: float) -> Vector2:
	var p := Vector2(-0.20, 0.46 - 0.018 * k)
	var g := 0.05 * k
	p += Vector2(0.30, 0.0).rotated(-g)
	g += 0.20 * k
	p += Vector2(CUELLO.z - 0.10 + 0.01 * k, CUELLO.y - 0.46 - 0.012 * k).rotated(-g)
	g += 0.10 + 0.86 * k
	return p + Vector2(0.380, -0.034).rotated(-g)

static func _cuanto_baja(y: float) -> float:
	var menos := 0.0
	var mas := 1.0
	for i in range(14):
		var k := (menos + mas) / 2.0
		if _hocico(k).y > y:
			menos = k
		else:
			mas = k
	return mas

func largo() -> float:
	return 1.36

func ancho() -> float:
	return 2.0 * Escultor._mezcla(FLACO, GORDO, 2, _lleno(cual, lustre))[2]

func alto() -> float:
	return 0.50 + Escultor._mezcla(FLACO, GORDO, 2, _lleno(cual, lustre))[3]

func morro() -> float:
	return _hocico(_tope).x

# ---------------------------------------------------------------- el movimiento

func _process(dt: float) -> void:
	if esqueleto != null and is_visible_in_tree():
		_posar(dt)

func _giro(b: int, r: Vector3, mueve := Vector3.ZERO) -> void:
	esqueleto.set_bone_pose_rotation(b, Quaternion.from_euler(r))
	esqueleto.set_bone_pose_position(b, esqueleto.get_bone_rest(b).origin + mueve)

func _posar(dt: float) -> void:
	_t += dt
	for k in _w:
		_w[k] = move_toward(_w[k], 1.0 if haciendo == k else 0.0, dt * (4.5 if k != "come" else 2.4))
	var f: float = _lleno(cual, lustre)
	var anda: float = smoothstep(0.0, 1.0, _w.anda)
	var baja: float = smoothstep(0.0, 1.0, _w.come) * _tope
	var masca: float = maxf(_w.mastica, clampf(_w.come * 1.6 - 0.6, 0.0, 1.0))
	var medio: float = lerpf(0.088, 0.070, clampf(f, 0.0, 1.0))        # medio recorrido de la pezuña en el suelo
	_paso = fposmod(_paso + dt * velocidad * APOYO / (2.0 * medio), 1.0) if _w.anda > 0.0 else 0.0
	var ph: float = _paso * TAU
	var resuello: float = sin(_t * 2.1)
	var bajo := Vector3(0.0, -0.012 * anda - 0.018 * baja + 0.006 * anda * cos(ph * 2.0) + 0.003 * resuello * (1.0 - anda), 0.0)
	var menea: float = anda * lerpf(0.035, 0.075, clampf(f, 0.0, 1.0))
	_giro(CUERPO, Vector3(0.05 * baja, menea * 0.6 * sin(ph), menea * sin(ph + 0.6)), bajo)
	_giro(PECHO, Vector3(0.20 * baja, -menea * 1.1 * sin(ph), -menea * 0.5 * sin(ph + 0.6)))
	# la panza va detrás del cuerpo, y más cuanto más hay
	_giro(PANZA, Vector3.ZERO, Vector3(-0.020 * f * anda * sin(ph - 0.5), 0.010 * f * anda * cos(ph * 2.0 - 0.9) - 0.004 * f * resuello, 0.0))

	var bocado: float = _t * 13.0
	var mira: float = sin(_t * 0.43) * sin(_t * 0.19 + 1.0) * (1.0 - anda) * (1.0 - baja)
	var husmea: float = maxf(0.0, sin(_t * 0.31)) * sin(_t * 7.0) * 0.025 * (1.0 - masca)
	_giro(CABEZA, Vector3(0.10 + 0.05 * anda * sin(ph * 2.0) + 0.86 * baja + 0.03 * masca * sin(bocado) + husmea,
			0.30 * mira - menea * 0.7 * sin(ph) + 0.10 * baja * sin(_t * 1.3), 0.05 * mira + 0.03 * masca * sin(bocado * 0.5)),
			Vector3(0, -0.012 * baja, 0.01 * baja))
	_giro(QUIJADA, Vector3(masca * (0.13 + 0.13 * sin(bocado)) + (0.05 if tiene_billete() else 0.0), 0.0, 0.0), Vector3(0.011 * masca * cos(bocado), 0, 0))

	_oreja -= dt
	if _oreja < -0.35:
		_oreja = _azar.randf_range(1.2, 4.0)
	var sacude: float = sin(clampf(-_oreja / 0.35, 0.0, 1.0) * TAU * 2.0) * 0.30
	var bota: float = 0.10 * anda * sin(ph * 2.0 - 0.8) + 0.05 * masca * sin(bocado)
	_giro(OREJA_I, Vector3(bota + sacude, 0, 0))
	_giro(OREJA_D, Vector3(bota + sacude * 0.3, 0, 0))
	_pestaneo -= dt
	if _pestaneo < -0.16:
		_pestaneo = _azar.randf_range(1.5, 4.5)
	var ojo: float = 1.0 - 0.92 * sin(clampf(-_pestaneo / 0.16, 0.0, 1.0) * PI)
	for b in [OJO_I, OJO_D]:
		esqueleto.set_bone_pose_scale(b, Vector3(1.0, ojo, 1.0))
	_giro(RABO, Vector3(0.10 * sin(_t * 2.3), 0.30 * sin(_t * 5.0) * (0.35 + 0.65 * maxf(maxf(masca, anda), maxf(0.0, sin(_t * 0.7)))), 0.0))

	for i in range(4):
		var u: float = fposmod(_paso + FASE[i], 1.0)
		var pie := Vector2.ZERO                                 # (z, y) de la pezuña desde su sitio
		if u < APOYO:
			pie.x = lerpf(medio, -medio, u / APOYO)
		else:
			var s: float = (u - APOYO) / (1.0 - APOYO)
			pie = Vector2(lerpf(-medio, medio, smoothstep(0.0, 1.0, s)), 0.055 * sin(PI * s))
		pie *= anda
		_pata(i, pie, bajo.y + (-0.040 * baja if i < 2 else 0.0))

## La pata, con dos huesos: la rodilla de delante dobla hacia delante y el corvejón hacia atrás.
func _pata(i: int, pie: Vector2, cadera_y: float) -> void:
	var a := CADERA - RODILLA
	var b := RODILLA
	var a_pie := Vector2(pie.x, pie.y - CADERA - cadera_y)
	var d: float = clampf(a_pie.length(), 0.05, a + b - 0.0004)
	var hacia: float = atan2(-a_pie.x, -a_pie.y)
	var ga: float = acos(clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0))
	var gb: float = acos(clampf((b * b + d * d - a * a) / (2.0 * b * d), -1.0, 1.0))
	var s := -1.0 if i < 2 else 1.0
	_giro(MUSLO + i, Vector3(hacia + s * ga, 0, 0), Vector3(0, cadera_y, 0))
	_giro(CANA + i, Vector3(-s * (ga + gb), 0, 0))

# ---------------------------------------------------------------- las medidas

static func _padre(b: int) -> int:
	match b:
		RAIZ: return -1
		CUERPO: return RAIZ
		PECHO, PANZA, RABO: return CUERPO
		CABEZA: return PECHO
		QUIJADA, OREJA_I, OREJA_D, OJO_I, OJO_D: return CABEZA
	return RAIZ if b < CANA else MUSLO + b - CANA

static func _lleno(quien: int, n: int) -> float:
	return LLENO[quien][n]

func _boca() -> Vector3:
	return Vector3(0.015, 0.012, 0.225)

# ---------------------------------------------------------------- la malla

static func _hacer(quien: int, n: int) -> Dictionary:
	var clave := "%d|%d" % [quien, n]
	if not _hechas.has(clave):
		_hechas[clave] = Escultor.new().hacer(quien, _lleno(quien, n))
	return _hechas[clave]

## el pelo coge brillo con el lustre
static func _mate(n: int) -> StandardMaterial3D:
	if not _mates.has(n):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = [1.0, 0.85, 0.68, 0.52][n]
		m.metallic_specular = 0.35
		m.rim_enabled = true            # (el borde claro de todo lo del pueblo: parts.gd)
		m.rim = 0.35
		m.rim_tint = 0.6
		_mates[n] = m
	return _mates[n]

class Escultor:
	var v := PackedVector3Array()
	var nor := PackedVector3Array()
	var col := PackedColorArray()
	var hue := PackedInt32Array()
	var pes := PackedFloat32Array()
	var idx := PackedInt32Array()
	var quien := 0
	var f := 0.0
	var sitios := []
	var piel: Color
	var claro: Color
	var oscuro: Color
	var hocico: Color
	var pezuna: Color
	var _desde := 0
	var _idx_desde := 0

	static func _mezcla(flaca: Array, gorda: Array, k: int, f: float) -> Array:
		var out := []
		for j in range(5):
			out.append(lerpf(flaca[k][j], gorda[k][j], f))
		return out

	## La sección en z, con una curva suave por las de la tabla: [centro y, medio ancho, arriba, abajo]
	static func _seccion(flaca: Array, gorda: Array, f: float, z: float) -> Array:
		var n := flaca.size()
		var k := 0
		while k < n - 2 and z > flaca[k + 1][0]:
			k += 1
		var u: float = clampf((z - flaca[k][0]) / (flaca[k + 1][0] - flaca[k][0]), 0.0, 1.0)
		var a := _mezcla(flaca, gorda, maxi(k - 1, 0), f)
		var b := _mezcla(flaca, gorda, k, f)
		var c := _mezcla(flaca, gorda, k + 1, f)
		var d := _mezcla(flaca, gorda, mini(k + 2, n - 1), f)
		var out := []
		for j in range(1, 5):
			out.append(cubic_interpolate(b[j], c[j], a[j], d[j], u))
		return out

	static func _en_cara(f: float, z: float, ang: float, fuera := 1.0) -> Vector3:
		var s := _seccion(CARA_FLACA, CARA_GORDA, f, z)
		return Vector3(s[1] * sin(ang) * fuera, s[0] + (s[2] if cos(ang) > 0.0 else s[3]) * cos(ang) * fuera, z)

	static func c(hex: int) -> Color:
		return Color.hex((hex << 8) | 0xff)

	func hacer(q: int, lleno: float) -> Dictionary:
		quien = q
		f = lleno
		if quien == 0:
			piel = c(0xf2aea4); claro = c(0xf9cdc0); oscuro = c(0xd98982); hocico = c(0xe67f86); pezuna = c(0x6d5148)
		else:
			piel = c(0x453a40); claro = c(0xefbfae); oscuro = c(0x2d262b); hocico = c(0xb97b80); pezuna = c(0x2a2224)
		if f < 0.2:                     # flaco, el pelo apagado
			piel = piel.lerp(c(0xb9a79c), 0.20 - f * 0.6)
		_articulaciones()
		_cuerpo()
		_cabeza()
		_quijada()
		for lado in [1.0, -1.0]:
			_ojo(lado)
			_oreja(lado)
		_rabo()
		for i in range(4):
			_una_pata(i)
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = nor
		a[Mesh.ARRAY_COLOR] = col
		a[Mesh.ARRAY_BONES] = hue
		a[Mesh.ARRAY_WEIGHTS] = pes
		a[Mesh.ARRAY_INDEX] = idx
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return {"malla": m, "sitios": sitios}

	func _articulaciones() -> void:
		sitios.resize(HUESOS)
		sitios[RAIZ] = Vector3.ZERO
		sitios[CUERPO] = Vector3(0, 0.46, -0.20)
		sitios[PECHO] = Vector3(0, 0.46, 0.10)
		sitios[PANZA] = Vector3(0, 0.36, -0.05)
		sitios[CABEZA] = CUELLO
		sitios[QUIJADA] = CUELLO + Vector3(0, -0.075, 0.075)
		for k in range(2):
			var s := 1.0 - 2.0 * k
			sitios[OREJA_I + k] = CUELLO + _en_cara(f, 0.005, s * 0.72, 0.94)
			sitios[OJO_I + k] = CUELLO + _en_cara(f, 0.150, s * 0.98, 0.97)
		sitios[RABO] = Vector3(0, 0.475 + 0.06, -0.38 - _culo() * 0.90)
		var abre := lerpf(0.078, 0.138, f)
		for i in range(4):
			sitios[MUSLO + i] = Vector3(LADO[i] * abre, CADERA, PATA_Z[i])
			sitios[CANA + i] = Vector3(LADO[i] * abre, RODILLA, PATA_Z[i])

	func _culo() -> float:
		return lerpf(0.125, 0.165, f)

	# -------- piezas sueltas: se añaden puntos y caras, y al cerrar se orientan y se les hacen las normales

	func _empieza() -> void:
		_desde = v.size()
		_idx_desde = idx.size()

	func _punto(p: Vector3, tono: Color, h: Array) -> int:
		v.append(p)
		nor.append(Vector3.ZERO)
		col.append(tono)
		var suma := 0.0
		for k in range(0, h.size(), 2):
			suma += h[k + 1]
		for k in range(4):
			if k * 2 < h.size():
				hue.append(h[k * 2])
				pes.append(h[k * 2 + 1] / suma)
			else:
				hue.append(0)
				pes.append(0.0)
		return v.size() - 1

	func _acaba() -> void:
		var vol := 0.0
		for k in range(_idx_desde, idx.size(), 3):
			var a := v[idx[k]]
			vol += a.dot((v[idx[k + 2]] - a).cross(v[idx[k + 1]] - a))
		if vol < 0.0:
			for k in range(_idx_desde, idx.size(), 3):
				var t := idx[k + 1]
				idx[k + 1] = idx[k + 2]
				idx[k + 2] = t
		for k in range(_idx_desde, idx.size(), 3):
			var a := v[idx[k]]
			var n := (v[idx[k + 2]] - a).cross(v[idx[k + 1]] - a)
			for j in range(3):
				nor[idx[k + j]] += n
		for k in range(_desde, v.size()):
			nor[k] = nor[k].normalized()

	## Un tubo por aros. Cada aro: [centro, eje U, eje V, radio U, radio V arriba, radio V abajo, exponente].
	## `tono` y `huesos` reciben el punto y su ángulo (0 = arriba, por V).
	func _tubo(aros: Array, seg: int, tono: Callable, huesos: Callable, tapas := true) -> void:
		_empieza()
		for r in aros:
			for s in range(seg):
				var ang := TAU * s / seg
				var sn := sin(ang)
				var cs := cos(ang)
				var e: float = 2.0 / r[6]
				var p: Vector3 = r[0] + r[1] * (r[3] * signf(sn) * pow(absf(sn), e)) + r[2] * ((r[4] if cs > 0.0 else r[5]) * signf(cs) * pow(absf(cs), e))
				_punto(p, tono.call(p, ang), huesos.call(p))
		for k in range(aros.size() - 1):
			for s in range(seg):
				var a := _desde + k * seg + s
				var b := _desde + k * seg + (s + 1) % seg
				idx.append_array([a, a + seg, b, b, a + seg, b + seg])
		if tapas:
			for fin in [0, aros.size() - 1]:
				var p: Vector3 = aros[fin][0]
				var m := _punto(p, tono.call(p, -1.0), huesos.call(p))
				for s in range(seg):
					var a: int = _desde + fin * seg + s
					var b: int = _desde + fin * seg + (s + 1) % seg
					idx.append_array([m, a, b] if fin == 0 else [m, b, a])
		_acaba()

	func _bola(centro: Vector3, r: Vector3, tono: Color, h: Array, seg := 8, anillos := 5) -> void:
		var aros := []
		for k in range(1, anillos):
			var a := PI * k / anillos
			aros.append([centro + Vector3(0, 0, -r.z * cos(a)), Vector3.RIGHT, Vector3.UP, r.x * sin(a), r.y * sin(a), r.y * sin(a), 2.0])
		_tubo(aros, seg, func(_p, _a): return tono, func(_p): return h)

	# -------- el cuerpo

	## Bamboleos lleva una faja clara por los hombros, que le baja a las manos
	func _faja(z: float) -> bool:
		return quien == 1 and z > 0.115 and z < 0.275

	func _tono_cuerpo(p: Vector3, ang: float) -> Color:
		var t := claro if _faja(p.z) else piel
		if quien == 0:
			# Chris: dos manchas pardas, una en el anca y otra en el lomo
			t = t.lerp(claro, 0.55 * clampf(-cos(ang), 0.0, 1.0))
			var anca := Vector3((p.x - 0.12) / 0.15, (p.y - 0.60) / 0.13, (p.z + 0.27) / 0.15).length()
			var lomo := Vector3((p.x + 0.08) / 0.12, (p.y - 0.63) / 0.10, (p.z - 0.05) / 0.11).length()
			t = t.lerp(c(0x9a6a5c), smoothstep(1.12, 0.80, minf(anca, lomo)))
		if f < 0.45 and ang >= 0.0 and p.z > -0.12 and p.z < 0.21 and absf(cos(ang)) < 0.75:   # las costillas
			t = t.darkened(0.16 * (1.0 - f / 0.45) * maxf(0.0, sin(p.z * 96.0)))
		return t.darkened(0.16 * clampf(-cos(ang) - 0.35, 0.0, 1.0))        # en sombra por debajo

	func _huesos_cuerpo(p: Vector3) -> Array:
		var pecho := smoothstep(-0.12, 0.20, p.z)
		var cab := 0.65 * smoothstep(0.31, 0.44, p.z)
		var panza := smoothstep(0.44, 0.24, p.y) * smoothstep(-0.40, -0.18, p.z) * smoothstep(0.28, 0.08, p.z) * 0.85
		return [CUERPO, (1.0 - pecho) * (1.0 - panza) * (1.0 - cab) + 0.0001, PECHO, pecho * (1.0 - panza) * (1.0 - cab), PANZA, panza, CABEZA, cab]

	func _cuerpo() -> void:
		var aros := []
		var culo := _culo()
		var base := _seccion(FLACO, GORDO, f, -0.38)
		for k in range(5):                                  # las ancas, redondas
			var a := PI / 2.0 * (k + 0.35) / 5.0
			var r := sin(a)
			aros.append([Vector3(0, base[0] + 0.03 * (1.0 - r), -0.38 - culo * cos(a)), Vector3.RIGHT, Vector3.UP, base[1] * r, base[2] * r, base[3] * r, 2.0])
		var zs := []
		for k in range(27):
			zs.append(-0.38 + 0.78 * k / 26.0)
		if quien == 1:
			zs.append_array([0.113, 0.117, 0.273, 0.277])
			zs.sort()
		for z in zs:
			var s := _seccion(FLACO, GORDO, f, z)
			var flaco := clampf(1.0 - f / 0.45, 0.0, 1.0)
			var hueso := flaco * 0.004 * sin(z * 96.0 + PI) if z > -0.12 and z < 0.21 else 0.0
			hueso += flaco * 0.012 * exp(-pow((z + 0.30) / 0.05, 2.0))                          # la cadera marcada
			aros.append([Vector3(0, s[0], z), Vector3.RIGHT, Vector3.UP, s[1] + hueso, s[2], s[3], lerpf(1.82, 2.12, clampf(f, 0.0, 1.0))])
		_tubo(aros, 26, _tono_cuerpo, _huesos_cuerpo)

	# -------- la cabeza

	func _tono_cara(p: Vector3, ang: float) -> Color:
		var q := p - CUELLO
		if q.z > 0.345:
			return hocico
		var t := piel
		if quien == 0:
			t = t.lerp(claro, 0.45 * clampf(-cos(ang), 0.0, 1.0))
			t = t.lerp(c(0x9a6a5c), smoothstep(1.15, 0.80, ((q - Vector3(-0.115, 0.075, 0.125)) / Vector3(0.075, 0.062, 0.058)).length()))
			t = t.lerp(c(0xe88f8a), 0.55 * exp(-pow((q.z - 0.10) / 0.05, 2.0)) * clampf(absf(sin(ang)) - 0.3 - 0.6 * cos(ang), 0.0, 1.0))   # carrillos
		else:
			t = t.lerp(claro, smoothstep(0.235, 0.275, q.z))                # el morro, claro
		if ang > PI * 0.78 and ang < PI * 1.22 and q.z > 0.13:
			t = t.lerp(c(0x7d3b40), 0.7)                                    # el cielo de la boca
		return t.lerp(hocico, 0.5 * smoothstep(0.27, 0.345, q.z))

	func _huesos_cara(p: Vector3) -> Array:
		var q := p.z - CUELLO.z
		var cuello := 0.35 * smoothstep(0.02, -0.12, q)
		return [CABEZA, 1.0 - cuello, PECHO, cuello]

	func _cabeza() -> void:
		var aros := []
		for z in [-0.12, -0.075, -0.02, 0.03, 0.08, 0.125, 0.17, 0.21, 0.25, 0.29, 0.325, 0.343, 0.347, 0.365]:
			var s := _seccion(CARA_FLACA, CARA_GORDA, f, z)
			aros.append([CUELLO + Vector3(0, s[0], z), Vector3.RIGHT, Vector3.UP, s[1], s[2], s[3], 2.15])
		var u := _seccion(CARA_FLACA, CARA_GORDA, f, 0.365)
		aros.append([CUELLO + Vector3(0, u[0], 0.377), Vector3.RIGHT, Vector3.UP, u[1] * 0.93, u[2] * 0.93, u[3] * 0.93, 2.15])
		aros.append([CUELLO + Vector3(0, u[0], 0.380), Vector3.RIGHT, Vector3.UP, u[1] * 0.80, u[2] * 0.80, u[3] * 0.80, 2.15])
		_tubo(aros, 18, _tono_cara, _huesos_cara)
		for s in [1.0, -1.0]:
			_bola(CUELLO + Vector3(s * 0.027, u[0] + 0.004, 0.379), Vector3(0.0125, 0.021, 0.006), c(0x6b2f38), [CABEZA, 1.0], 8, 4)

	func _quijada() -> void:
		var o: Vector3 = sitios[QUIJADA]
		var g := clampf(f, 0.0, 1.0)
		var boca := c(0x8b3f46)
		var fondo := claro if quien == 0 else claro.darkened(0.12)
		var aros := []
		for r in [[-0.04, 0.050, 0.014, 0.020], [0.02, 0.066, 0.020, 0.034], [0.09, 0.062, 0.022, 0.036], [0.16, 0.052, 0.022, 0.031], [0.215, 0.043, 0.020, 0.025], [0.245, 0.028, 0.014, 0.015]]:
			aros.append([o + Vector3(0, -0.012 - 0.010 * g - (0.018 * g if r[0] < 0.1 else 0.0), r[0]), Vector3.RIGHT, Vector3.UP, r[1] * (1.0 + 0.18 * g), r[2], r[3] * (1.0 + 0.35 * g), 2.3])
		var piel_q := piel
		_tubo(aros, 12, func(p, a): return boca if a >= 0.0 and cos(a) > 0.55 else (fondo if p.z - o.z > 0.12 else piel_q.lerp(fondo, 0.4)), func(_p): return [QUIJADA, 1.0])

	func _ojo(lado: float) -> void:
		var h := OJO_I if lado > 0.0 else OJO_D
		var p: Vector3 = sitios[h]
		var fuera := Vector3(lado * 0.80, 0.42, 0.42).normalized()
		_bola(p - fuera * 0.0075, Vector3(0.0205, 0.0245, 0.0245), oscuro if quien == 0 else c(0x6a565b), [CABEZA, 1.0])
		_bola(p + fuera * 0.005, Vector3(0.0165, 0.0200, 0.0190), c(0x1d1517), [h, 1.0])
		_bola(p + fuera * 0.0185 + Vector3(0, 0.007, 0.004), Vector3.ONE * 0.0050, c(0xffffff), [h, 1.0], 6, 4)

	# -------- las orejas: las de Chris, tiesas; las de Bamboleos, caídas sobre los ojos

	func _oreja(lado: float) -> void:
		var h := OREJA_I if lado > 0.0 else OREJA_D
		var o: Vector3 = sitios[h]
		var tiesa := quien == 0
		var largo_o := 0.150 if tiesa else 0.185
		var ancho_o := 0.058 if tiesa else 0.070
		var pasos := 7
		var p := o - Vector3(0, 0.015, 0)
		var aros := []
		for k in range(pasos + 1):
			var t := float(k) / pasos
			# hacia dónde crece: tiesa, arriba y un poco afuera; caída, sube, dobla y cuelga por delante
			var gira := lerpf(-0.10, 0.35, t) if tiesa else lerpf(0.15, 2.45, smoothstep(0.0, 0.75, t))
			var dir := Vector3(lado * (0.42 if tiesa else 0.38), cos(gira), sin(gira)).normalized()
			var lateral := (Vector3(1, 0, -lado * 0.55)).normalized()
			lateral = (lateral - dir * lateral.dot(dir)).normalized()
			var cara := dir.cross(lateral).normalized()
			if cara.z < 0.0 and k == 0:
				cara = -cara
			elif k > 0 and cara.dot(aros[-1][2]) < 0.0:
				cara = -cara
			var w := ancho_o * (sin(PI * clampf(0.20 + 0.80 * t, 0.0, 1.0)) * 0.98 + 0.02) * (1.0 if t < 0.999 else 0.4)
			# (por delante, hueca: ese lado casi plano)
			aros.append([p, lateral, cara, w, 0.004, 0.017 * (1.0 - 0.7 * t), 2.0])
			p += dir * (largo_o / pasos)
		var dentro := c(0xe8908d) if quien == 0 else c(0x8d5f66)
		var por := piel if quien == 0 else oscuro.lerp(piel, 0.5)
		_tubo(aros, 10, func(_q, a): return dentro if a >= 0.0 and cos(a) > 0.3 else por, func(_q): return [h, 1.0])

	func _rabo() -> void:
		var o: Vector3 = sitios[RABO]
		var centros := []
		var r := 0.030
		for k in range(17):
			var t := k / 16.0
			var a := t * TAU * 1.35
			centros.append(o + Vector3(r * sin(a) * smoothstep(0.0, 0.2, t), 0.012 + r * (1.0 - cos(a)) * 0.9 - 0.02 * t, 0.030 - 0.115 * t))
		var aros := []
		for k in range(centros.size()):
			var d: Vector3 = (centros[mini(k + 1, 16)] - centros[maxi(k - 1, 0)]).normalized()
			var uu := d.cross(Vector3.UP).normalized()
			if k > 0 and uu.dot(aros[-1][1]) < 0.0:
				uu = -uu
			var g := lerpf(0.0135, 0.0060, k / 16.0)
			aros.append([centros[k], uu, uu.cross(d).normalized(), g, g, g, 2.0])
		var t0 := piel if quien == 0 else oscuro.lerp(piel, 0.6)
		_tubo(aros, 6, func(_p, _a): return t0, func(_p): return [RABO, 1.0])

	# -------- las patas

	func _una_pata(i: int) -> void:
		var o: Vector3 = sitios[MUSLO + i]
		var trasera := i >= 2
		var g := clampf(f, 0.0, 1.1)
		var muslo := MUSLO + i
		var cana := CANA + i
		# y, corrimiento z, radio x, radio z hacia delante, hacia atrás
		var t := []
		if trasera:
			t = [[0.47, 0.01, 0.045, 0.060, 0.060], [0.42, 0.0, 0.066, 0.094, 0.096], [0.34, 0.0, 0.068, 0.092, 0.100], [0.26, -0.006, 0.054, 0.064, 0.070],
				[0.20, -0.016, 0.040, 0.042, 0.044], [0.165, -0.022, 0.035, 0.034, 0.036], [0.11, -0.012, 0.029, 0.029, 0.029], [0.060, 0.0, 0.031, 0.031, 0.031], [0.042, 0.003, 0.034, 0.036, 0.033]]
		else:
			t = [[0.45, 0.0, 0.040, 0.050, 0.050], [0.40, 0.0, 0.058, 0.070, 0.070], [0.32, 0.0, 0.056, 0.062, 0.064], [0.25, 0.002, 0.045, 0.047, 0.048],
				[0.19, 0.004, 0.038, 0.040, 0.038], [0.165, 0.005, 0.036, 0.038, 0.035], [0.11, 0.002, 0.029, 0.029, 0.029], [0.060, 0.0, 0.031, 0.031, 0.031], [0.042, 0.003, 0.034, 0.036, 0.033]]
		var aros := []
		for r in t:
			var gordo: float = 1.0 + g * (0.42 if r[0] > 0.24 else 0.22)
			aros.append([Vector3(o.x, r[0], o.z + r[1]), Vector3.RIGHT, Vector3.BACK, r[2] * gordo, r[3] * gordo, r[4] * gordo, 2.0])
		var base := claro if quien == 1 and not trasera else piel
		var barro := c(0xa98665) if quien == 0 else c(0x7c6350)
		var tono := func(p, _a): return base.lerp(barro, 0.45 * smoothstep(0.17, 0.05, p.y))        # el barro seco de la gorrinera
		_tubo(aros, 10, tono, func(p):
			var k: float = smoothstep(RODILLA + 0.035, RODILLA - 0.035, p.y)
			var arriba: float = 0.75 * smoothstep(0.36, 0.44, p.y)
			return [muslo, (1.0 - k) * (1.0 - arriba) + 0.0001, cana, k, CUERPO if trasera else PECHO, arriba])
		# la pezuña, hendida
		var ancha := 1.0 + g * 0.22
		for s in [1.0, -1.0]:
			var x: float = o.x + s * 0.0165 * ancha
			_tubo([[Vector3(x, 0.0, o.z + 0.010), Vector3.RIGHT, Vector3.BACK, 0.0165 * ancha, 0.040 * ancha, 0.034 * ancha, 2.3],
				[Vector3(x, 0.012, o.z + 0.009), Vector3.RIGHT, Vector3.BACK, 0.0165 * ancha, 0.038 * ancha, 0.034 * ancha, 2.3],
				[Vector3(x - s * 0.002, 0.046, o.z + 0.003), Vector3.RIGHT, Vector3.BACK, 0.0150 * ancha, 0.027 * ancha, 0.027 * ancha, 2.2]],
				8, func(_p, _a): return pezuna, func(_p): return [cana, 1.0])

# ---------------------------------------------------------------- el medio billete

## Medio billete, de `lado` metros de alto: roto a mordiscos por un borde. `doblado`, como cuelga de la boca (nace en el
## origen y sale hacia +Z); si no, plano y de pie en el plano XY, centrado, para el marco.
static func billete_malla(lado: float, doblado: bool) -> ArrayMesh:
	var clave := "%.3f|%s" % [lado, doblado]
	if _billete_mallas.has(clave):
		return _billete_mallas[clave]
	var roto := [0.93, 0.80, 0.98, 0.86, 1.0, 0.83, 0.95, 0.78, 0.90]      # hasta dónde llega el papel en cada fila
	var filas := roto.size()
	var cols := 7
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in range(filas):
		for j in range(cols):
			var y := float(i) / (filas - 1)
			var x: float = roto[i] * j / (cols - 1)
			uv.append(Vector2(x, y))
			if doblado:
				var z := lado * (1.0 - x) - 0.03
				var cae := 0.9 * z * z / lado + 0.012 * sin(y * 7.0)
				v.append(Vector3(lado * (y - 0.5), -maxf(cae, -0.004), z))
				n.append(Vector3(0, 1, 0.5).normalized())
			else:
				v.append(Vector3(lado * (x - 0.5), lado * (0.5 - y), 0.0))
				n.append(Vector3(0, 0, 1))
	for i in range(filas - 1):
		for j in range(cols - 1):
			var a := i * cols + j
			idx.append_array([a, a + 1, a + cols, a + 1, a + cols + 1, a + cols])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	_billete_mallas[clave] = m
	return m

const CIFRAS := {"5": ["111", "100", "111", "001", "111"], "0": ["111", "101", "101", "101", "111"]}

## El dibujo, de mentira: morado, con un arco y la cifra. Nada de un billete de verdad.
static func billete_material() -> StandardMaterial3D:
	if _billete_mat != null:
		return _billete_mat
	var n := 96
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var fondo := Color(0.80, 0.70, 0.88)
	for y in range(n):
		for x in range(n):
			var k := fondo.lerp(Color(0.66, 0.50, 0.80), 0.5 + 0.5 * sin(x * 0.21 + sin(y * 0.16) * 1.6))
			var d := Vector2((x - 66) / 22.0, (y - 58) / 38.0)
			if x > 44 and x < 88 and y < 88 and (d.length() < 1.0 or y > 58):
				k = Color(0.52, 0.34, 0.68) if d.length() > 0.72 or y > 80 else Color(0.88, 0.82, 0.93)
			if x < 3 or y < 3 or y > n - 4:
				k = Color(0.93, 0.90, 0.95)
			img.set_pixel(x, y, k)
	var cx := 8
	for l in "500":
		for fy in range(5):
			for fx in range(3):
				if CIFRAS[l][fy][fx] == "1":
					img.fill_rect(Rect2i(cx + fx * 4, 10 + fy * 5, 4, 5), Color(0.30, 0.14, 0.44))
		cx += 15
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	_billete_mat = m
	return m
