extends "res://scripts/obra.gd"
## The town's fair banners. ONE text and ONE look for them all (the user, 2 Dec 2026, over the banner hung across the
## Calle del Salvador at the mouth of the Calle de Cervantes: «Yo pondría el de jornadas del azafrán que ya tenemos y
## lo dejamos como editable. Y así cuando hagamos eventos modificamos todos los carteles a la vez con solo un cambio»).
##
## What they say, their letters' colours and their cloth: godot/data/pancarta.json (one edit changes them all, the bus
## station's included: estacion.gd reads its words and its cloth from here). Where the free-hanging ones hang: its
## "sitios" (this script hangs them, on ropes from wall to wall, or from an iron pole on the pavement where a site says
## "postes"). For an event at run time, Pancarta.cambiar([...])
## rewrites every banner's lines at once.

const DATA := "res://data/pancarta.json"
static var _datos: Dictionary = {}
static var _tela: StandardMaterial3D = null
static var letreros: Array = []           # every banner line in the game: [Label3D, which line]
## The market's look, all Tuesday (mercao.gd: cambiar(its lines, true)); the user, 7 Dec 2026, over the real market's
## poster: «que tenga colores completamente distintos para llamar la atención»: a pale grey cloth, navy letters with a
## white edge, a heap of fruit and vegetables in the corners (tools/pancarta/frutas.py, drawn there: the poster itself,
## with the town's arms on it, is not used). Everything that wears the cloth or shows the fair's own look signs up here.
const MERCADO_TELA := Color(0.86, 0.87, 0.85)
const MERCADO_LETRA := Color(0.09, 0.2, 0.44)
const FRUTAS := "res://assets/pancarta/frutas.png"
static var _mercado := false
static var telas_mas: Array = []          # [material, its place]: more cloths of the banners' colour (the Arcos' canvas; alpha kept)
static var ocultas: Array = []            # [material, its place]: what goes on the market's day (the corner poster's saffron)
static var frutas_n: Array = []           # the fruit pictures, shown only then
static var _frutas_m: Array = []          # their two materials, as drawn and mirrored

const MERCADO_2 := "EN EL RECINTO FERIAL"  # the market's second line (mercao.gd SIGN[1]): the fruit keep clear of it
var colgadas := 0                         # how many banners this hung (the self-test)
var postes_puestos := 0                   # the iron poles some of them hang from (the self-test)
var _letras: Array = []

## what the banners say and how they look (read once)
static func datos() -> Dictionary:
	if _datos.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		_datos = d if d is Dictionary else {"lineas": [], "tela": [0.93, 0.56, 0.16], "sitios": []}
	return _datos

static func linea(i: int) -> String:
	var ls: Array = datos().get("lineas", [])
	return String(ls[i]["texto"]) if i < ls.size() else ""

static func color(i: int) -> int:
	var ls: Array = datos().get("lineas", [])
	return String(ls[i]["color"]).hex_to_int() if i < ls.size() else 0x222222

## the cloth, the same material for every banner
static func tela() -> StandardMaterial3D:
	if _tela == null:
		var c: Array = datos().get("tela", [0.93, 0.56, 0.16])
		_tela = StandardMaterial3D.new()
		_tela.albedo_color = Color(float(c[0]), float(c[1]), float(c[2]))
		_tela.roughness = 0.9
	return _tela

## a banner's line, kept so cambiar() can reach it
static func apunta(l: Label3D, i: int, ancho := 0.0) -> void:     # (ancho: the room on the cloth, its letters shrunk to it)
	letreros.append([l, i])
	if ancho > 0.0:
		l.set_meta("pc_ancho", ancho)
		_ajusta(l)

## a line no wider than its cloth: its letters shrunk if they would run past the edges (the Santa Ana's banner is 4 m:
## «MARTES, EL MERCAO'» in bold with its white edge ran out of it, Eventos 7/12)
static func _ajusta(l: Label3D) -> void:
	if not l.has_meta("pc_ancho"):
		return
	if not l.has_meta("pc_px"):
		l.set_meta("pc_px", l.pixel_size)
	var px0: float = l.get_meta("pc_px")
	var f: Font = l.font if l.font != null else ThemeDB.fallback_font
	var tw: float = (f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x + l.outline_size * 2.0) * px0
	var room: float = l.get_meta("pc_ancho")
	l.pixel_size = px0 * minf(1.0, room / tw) if tw > 0.0 else px0

## for an event: every banner in the game says these lines from now on; `mercado`: in the market's look (else their own)
static func cambiar(lineas: Array, mercado := false) -> void:
	for e in letreros:
		var l = e[0]
		var i: int = e[1]
		if is_instance_valid(l) and i < lineas.size():
			(l as Label3D).text = String(lineas[i])
	aspecto(mercado)

## whether the banners wear the market's look now
static func es_mercado() -> bool:
	return _mercado

## the banners' look: the market's (on) or their own (data/pancarta.json)
static func aspecto(on: bool) -> void:
	_mercado = on
	var own: Array = datos().get("tela", [0.93, 0.56, 0.16])
	var c: Color = MERCADO_TELA if on else Color(float(own[0]), float(own[1]), float(own[2]))
	tela().albedo_color = c
	telas_mas = telas_mas.filter(func(e): return is_instance_valid(e[1]))
	for e in telas_mas:
		var m := e[0] as BaseMaterial3D
		var k: float = e[2]
		m.albedo_color = Color(c.r * k, c.g * k, c.b * k, m.albedo_color.a)
	ocultas = ocultas.filter(func(e): return is_instance_valid(e[1]))
	for e in ocultas:
		var m := e[0] as BaseMaterial3D
		m.albedo_color = Color(m.albedo_color.r, m.albedo_color.g, m.albedo_color.b, 0.0 if on else 1.0)
	frutas_n = frutas_n.filter(func(f): return is_instance_valid(f))
	for f in frutas_n:
		(f as Node3D).visible = on
	for e in letreros:
		if not is_instance_valid(e[0]):
			continue
		var l := e[0] as Label3D
		if not l.has_meta("pc_own"):
			l.set_meta("pc_own", [l.modulate, l.outline_modulate, l.outline_size, l.font])
		var o: Array = l.get_meta("pc_own")
		l.modulate = MERCADO_LETRA if on else o[0]
		l.outline_modulate = Color.WHITE if on else o[1]
		l.outline_size = maxi(int(o[2]), int(l.font_size * 0.16)) if on else int(o[2])
		l.font = _negrita() if on else o[3]                 # (the poster's letters are heavy)
		_ajusta(l)

## a cloth's other material (of the banners' colour) that follows the look
static var _bold: SystemFont = null
static func _negrita() -> SystemFont:
	if _bold == null:
		_bold = SystemFont.new()
		_bold.font_names = PackedStringArray(["Arial Black", "Arial", "DejaVu Sans", "sans-serif"])
		_bold.font_weight = 900
	return _bold

static func tela_mas(m: BaseMaterial3D, place: Node, k := 1.0) -> void:          # (k: a shade of it, the hems)
	telas_mas.append([m, place, k])

## a material that goes on the market's day
static func oculta(m: BaseMaterial3D, place: Node) -> void:
	ocultas.append([m, place])

## the fruit heap on a banner: `t` in `owner`'s frame is the middle of the picture, facing +z; w wide (h = w / 2); `mirror`
## for the right-hand corner. Hidden but on the market's day.
static func frutas(owner: Node3D, t: Transform3D, w: float, mirror := false) -> MeshInstance3D:
	if _frutas_m.is_empty():
		for k in range(2):
			var fm := StandardMaterial3D.new()
			fm.albedo_texture = load(FRUTAS)
			fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			fm.alpha_scissor_threshold = 0.5
			fm.roughness = 0.9
			if k == 1:
				fm.uv1_scale = Vector3(-1.0, 1.0, 1.0)
				fm.uv1_offset = Vector3(1.0, 0.0, 0.0)
			_frutas_m.append(fm)
	var q := QuadMesh.new()
	q.size = Vector2(w, w / 2.0)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = _frutas_m[1 if mirror else 0]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.transform = t
	mi.visible = _mercado
	owner.add_child(mi)
	frutas_n.append(mi)
	return mi

## both corners of a banner's foot, in `owner`'s frame `xf` (+x along the banner, +z out of its face): from x0 to x1,
## its foot at y0, z out; as wide as the room the second line leaves (`room`: that line's half-width from the middle)
## the half-width of the market's second line in its bold letters with their white edge, `px` pixels of `pixel` m, and
## a hand clear of it (the fruit stood on its first and last letters, Eventos 7/12)
static func media_linea2(px: int, pixel: float) -> float:
	var tw: float = _negrita().get_string_size(MERCADO_2, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + px * 0.32
	return tw * pixel / 2.0 + 0.1

static func frutas_esquinas(owner: Node3D, xf: Transform3D, x0: float, x1: float, y0: float, z: float, room: float) -> void:
	var mid := (x0 + x1) / 2.0
	var w := minf(0.96, (mid - room) - x0 - 0.12)
	if w < 0.3:
		return
	frutas(owner, xf * Transform3D(Basis(), Vector3(x0 + 0.06 + w / 2.0, y0 + 0.04 + w / 4.0, z)), w)
	frutas(owner, xf * Transform3D(Basis(), Vector3(x1 - 0.06 - w / 2.0, y0 + 0.04 + w / 4.0, z)), w, true)

func _material(key) -> Material:
	if key is String and String(key) == "pancarta":
		return tela()
	return super(key)

func build(world) -> void:
	W = world
	level = 0.0
	W.add_child(self)
	letreros = letreros.filter(func(e): return is_instance_valid(e[0]))
	for s in datos().get("sitios", []):
		_colgar(s)
	_commit()
	aspecto(false)                       # (a world built anew wears their own look: mercao.gd puts the market's on again)

## one banner between two walls: the cloth in the middle of the span, two ropes to each wall, its words on both faces
func _colgar(s: Dictionary) -> void:
	var a := Vector2(float(s["a"][0]), float(s["a"][1]))
	var b := Vector2(float(s["b"][0]), float(s["b"][1]))
	var w: float = float(s.get("ancho", 5.0))
	var hb: float = float(s.get("alto", 4.3))
	var an: Array = s.get("anclas", [5.5, 5.5])
	var postes: Array = s.get("postes", [false, false])    # an end tied to an iron pole on the pavement, not to a wall
	var span := face(a, b, 0.0)
	var g := MapData.height((a + b) / 2.0)
	var ya := MapData.height(a) + float(an[0])
	var yb := MapData.height(b) + float(an[1])
	var x0 := (span - w) / 2.0
	var x1 := x0 + w
	var y0 := g + hb
	var y1 := y0 + 1.25
	pieces += 1
	box(x0, y0, -0.01, w, 1.25, 0.02, "pancarta")
	box(x0 - 0.004, y1 - 0.04, -0.016, w + 0.008, 0.044, 0.032, 0xe8e2d0)    # its hems, top and foot (a hair past the cloth)
	box(x0 - 0.004, y0 - 0.004, -0.016, w + 0.008, 0.044, 0.032, 0xe8e2d0)
	for e in [[0.0, ya, x0], [span, yb, x1]]:
		var ex: float = e[0]
		var ey: float = e[1]
		var cx: float = e[2]
		bar(Vector3(ex, ey, 0.0), Vector3(cx, y1 - 0.02, 0.0), 0.012, 0.012, 0x2a2a2a)
		bar(Vector3(ex, ey - 0.7, 0.0), Vector3(cx, y0 + 0.02, 0.0), 0.012, 0.012, 0x2a2a2a)
		if not (cx == x0 and bool(postes[0])) and not (cx == x1 and bool(postes[1])):
			box(ex - 0.03, ey - 0.75, -0.03, 0.06, 0.8, 0.06, 0x5a5a5a)    # the eye in the wall
	var mid := (x0 + x1) / 2.0
	for side in [1.0, -1.0]:
		for i in range(2):
			var at := Vector3(mid, y0 + (0.74 if i == 0 else 0.3), 0.028 * side)
			var l := _text(linea(i), at, 96 if i == 0 else 48, color(i), 0.0042)
			l.double_sided = false
			if side < 0.0:
				l.transform = _xf * Transform3D(Basis(Vector3.UP, PI), at)
			apunta(l, i, w - 0.24)
			_letras.append(l)
		var fxf := _xf if side > 0.0 else _xf * Transform3D(Basis(Vector3.UP, PI), Vector3(mid * 2.0, 0.0, 0.0))
		frutas_esquinas(self, fxf, x0, x1, y0, 0.03, media_linea2(48, 0.0042))
	colgadas += 1
	home()
	for i in range(2):
		if bool(postes[i]):
			_poste(a if i == 0 else b, float(an[i]))

## an iron pole on the pavement for a banner's end: its foot on the ground, its top a little over the ropes
func _poste(p: Vector2, alto: float) -> void:
	var g := MapData.height(p)
	var h := alto + 0.45
	drum(Vector3(p.x, g - 0.2, p.y), 0.065, 0.045, h + 0.2, 0x5f6466, 10)
	drum(Vector3(p.x, g + h, p.y), 0.05, 0.0, 0.08, 0x5f6466, 10)
	box(p.x - 0.1, g - 0.02, p.y - 0.1, 0.2, 0.05, 0.2, 0x6b6f70)
	solid(Vector3(p.x, g + h / 2.0, p.y), Vector3(0.14, h, 0.14))
	postes_puestos += 1

## the words this script hung (the self-test)
func letras() -> Array:
	return _letras
