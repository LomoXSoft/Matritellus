extends "res://scripts/obra.gd"
## Arcos 10. Separate portal and set from the neighbouring stationer's.
const ORIGIN := Vector2(-2100,-1800)
const HALF := 5.85
const D := 10.6
const TALL := 3.84
const TABLE := Vector2(0,5.55)
const OAK := 0xad6939
const EDGE := 0x653e2c
const TEAL := 0x236558
const INDOORS := 1<<10
const Product = preload("res://scripts/mueble.gd")
const Chara = preload("res://scripts/chara.gd")
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door := ORIGIN+Vector2(0,0.45)
var in_spawn := ORIGIN+Vector2(0,2.52)
var open := false
var people := {}
var gifts := {}
var enter_key := "uc_entrar"
var fitted := false

class Alumno extends Node3D:
	var id := ""
	var look_data := {}
	var p: Vector2

func build(world, at: Vector2, normal: Vector2) -> void:
	W = world
	name = "UniversidadComunal"
	door_out = at
	out_spawn = at+normal*1.52
	out_h = atan2(normal.x,normal.y)
	level = MapData.height(ORIGIN)
	for x in [-7,0,7]:
		for z in [-1,6,12]:
			level = maxf(level,MapData.height(ORIGIN+Vector2(x,z)))
	level += 0.18
	position = Vector3(ORIGIN.x,level,ORIGIN.y)
	W.add_child(self)
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(-7,-1),Vector2(7,-1),Vector2(7,12),Vector2(-7,12)]),level))
	visible = false

func prepare_visit(into: bool) -> void:
	if not into: return
	if not fitted:
		fitted = true
		_fit()
	sync_gifts()
	var game = W.get_parent()
	if people.has("felipe"):
		dress_felipe(game.stats.get("uc_padre_jersey",false) and game.universidad.cold())
	visible = true

func _process(_dt: float) -> void:
	if visible and W.get_parent().inside_of!=self:
		visible = false

func _block(p: Vector3,size: Vector3,col) -> void:
	cbox(p,size,col)
	solid(p,size)

func _piece(sku: String, at: Vector3, gift := false) -> Node3D:
	var m = Product.new()
	add_child(m)
	m.position = at
	m.build(sku,false)
	if gift: gifts[sku] = m
	return m

func sync_gifts() -> void:
	var record: Dictionary = W.get_parent().stats.get("uc_donados",{})
	for sku in gifts:
		gifts[sku].visible = record.has(sku)

func _fit() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Parts.col(0xfff4d2)
	_mats["lamp"] = _glow(m,1.1)
	# Mottled terrazzo tiles, skirting and a painted dado.
	box(-HALF,-0.13,0,HALF*2,0.13,D,0x998474)
	for i in 18:
		for j in 17:
			box(-HALF+i*0.65,0,j*0.625,0.644,0.007,0.619,[0xe1ceaf,0xe6d6be,0xdec7ab,0xe5d2b6][(i+j*3)%4])
	box(-HALF,TALL,0,HALF*2,0.15,D,0xffefd3)
	for z in [-0.08,D+0.08]:
		_block(Vector3(0,1.92,z),Vector3(HALF*2,3.84,0.16),0xf5dfb9)
	for side in [-1,1]:
		var x: float = side*HALF
		_block(Vector3(x+side*0.08,1.92,D/2),Vector3(0.16,3.84,D),0xffedcd)
		box(x-0.032,0,0,0.064,1.07,D,0x76a69a)
		box(x-0.046,1.06,0,0.092,0.075,D,TEAL)
		for j in 3:
			var z := 2.2+3.03*j
			_xf = Transform3D(Basis(Vector3.UP,-side*PI/2),Vector3(x,0,z))
			box(-1,1.31,0.02,2,1.92,0.08,0xa6cdd6)
			box(-1,1.31,0.11,2,0.49,0.024,0x8aac74)
			for k in 5:
				ball(Vector3(-0.74+k*0.35,1.8+0.1*sin(k),0.17),0.256,0x6a9659,1.17,8,4)
			for vx in [-1,0,1]:
				box(vx-0.045,1.28,0.44,0.09,2,0.08,0xfff4de)
			for vy in [1.27,2.6,3.22]:
				box(-1.04,vy,0.44,2.08,0.072,0.08,0xfff4de)
			box(-1.1,1.22,0.04,2.2,0.08,0.56,OAK)
			for k in 3+j:
				box(-1.04,3.24-k*0.07,0.53,2.08,0.061,0.02,0xd3a66d)
			for k in 13:
				box(-0.77+k*0.119,0.16,0.06,0.096,0.73,0.22,0xf5f2df)
			home()
	box(-1.14,0,0.01,2.28,2.66,0.08,EDGE)
	for x in [-1.04,0.04]:
		box(x,0.07,0.1,1,2.49,0.04,OAK)
		box(x+0.1,1.05,0.16,0.8,1.36,0.02,0xb1ccca)
	_text("SALIDA",Vector3(0,2.91,0.084),48,TEAL)
	for z in [2.4,5.7,9.1]:
		for x in [-2.7,2.7]:
			box(x-0.95,TALL-0.13,z-0.2,1.9,0.123,0.4,0x857867)
			box(x-0.91,TALL-0.14,z-0.155,1.82,0.022,0.31,"lamp")
		var l := OmniLight3D.new()
		l.position = Vector3(0,TALL-0.32,z)
		l.light_cull_mask = INDOORS
		l.light_color = Parts.col(0xffecc8)
		l.light_energy = 0.86
		l.omni_range = 9.0
		l.omni_attenuation = 0.68
		l.shadow_enabled = false
		add_child(l)
	# Old blackboard and a teacher's plaiting sample.
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,D))
	box(-2.27,1.06,0.02,4.54,2.11,0.09,EDGE)
	box(-2.18,1.14,0.12,4.36,1.94,0.04,0x204940)
	box(-2.3,1.04,0.13,4.6,0.09,0.15,OAK)
	_text("Escuela de pleita",Vector3(0,2.69,0.175),62,0xfff4cd,0.0058)
	_text("1. Cruzar     2. Apretar     3. Coser",Vector3(0,1.56,0.176),42,0xf8edcc,0.0048)
	for i in 9:
		var x := (i-4)*0.34
		for s in [-1,1]:
			bar(Vector3(x,2.06,0.18),Vector3(x+0.27,2.06+s*0.21,0.18),0.037,0.012,0xf2cc81)
	box(2.56,1.81,0.06,2.69,1.13,0.08,EDGE)
	box(2.62,1.87,0.15,2.57,1.01,0.04,0xdba955)
	_text("Material donado por\nD.ª Eufrasia",Vector3(3.895,2.37,0.205),46,EDGE,0.0047)
	home()
	for i in 4:
		for j in 2:
			_piece("serijo",Vector3(-4.84+i*0.61,0.012+0.436*j,D-0.53))
	# Two are lying on their sides so the mark on their bases is visible below the plaque.
	for x in [-4.23,-3.62]:
		var stool := _piece("serijo",Vector3(x,1.103,D-0.75))
		stool.rotation.x = PI/2
		_xf = Transform3D(Basis(Vector3.UP,PI),stool.position)
		_text("F.",Vector3(0,0,0.004),54,EDGE,0.0046)
		home()
	solid(Vector3(-3.92,0.43,D-0.53),Vector3(2.4,0.86,0.58))
	# Storage, coloured skeins and jars of unworked fibre.
	_block(Vector3(3.96,1.31,D-0.41),Vector3(2.83,2.62,0.54),EDGE)
	for j in 5:
		box(2.6,0.15+j*0.48,D-0.705,2.72,0.418,0.046,0x503329)
		for i in 7:
			ball(Vector3(2.82+i*0.37,0.34+j*0.48,D-0.8),0.185,[0xc96247,0xe5b44b,0x59866b,0x91a9bd,0x884765,0xeed697][(i+j*2)%6],0.87,10,6)
	_table(0,TABLE.y,3.12)
	_table(3.82,3.14,2.36)
	_table(-3.8,3.14,2.36)
	_piece("esterilla",Vector3(0,0.015,1.01),true)
	_piece("espuerta",Vector3(3.24,0.79,3.07),true)
	_piece("posavasos",Vector3(-3.1,0.79,3.1),true)
	_piece("serijo",Vector3(-1.01,0.79,5.46))
	for x in [-4.47,4.45,1.15]:
		var z := 5.51 if x==1.15 else 3.16
		drum(Vector3(x,0.79,z),0.13,0.15,0.22,TEAL,14)
		for i in 18:
			bar(Vector3(x,0.97,z),Vector3(x+0.16*sin(i*3),1.27+0.17*cos(i*9),z+0.14*cos(i)),0.019,0.023,0xd6ac60 if i%2 else 0x9c793a)
	for i in 13:
		var z := 5.18+0.017*i
		bar(Vector3(-0.44,0.805,z),Vector3(0.53,0.805,z+0.012*sin(i)),0.015,0.014,0xc58a44 if i%2 else 0xeec582)
	# Asunción's skeins and hook on her half of the teaching table.
	for j in 3:
		var x := 0.6+0.24*j
		ball(Vector3(x,0.9,5.63),0.126,[0xaa4865,0xffd770,0x378b7e][j],0.87,12,6)
		for k in 4:
			bar(Vector3(x-0.09,0.88+0.019*k,5.545),Vector3(x+0.07,0.84+0.019*k,5.537),0.012,0.012,[0xd76b83,0xffedb5,0x74beb0][j])
	bar(Vector3(0.7,0.813,5.22),Vector3(1.26,0.813,5.4),0.025,0.025,0xefce76)
	_chair("felipe",-0.69,6.51)
	_chair("asuncion",0.69,6.51)
	_commit()
	for node in get_children():
		if node is VisualInstance3D: node.layers = INDOORS

func _table(x: float,z: float,w: float) -> void:
	for a in [-1,1]:
		for b in [-1,1]:
			box(x+a*(w*0.5-0.1)-0.045,0,z+0.39*b-0.045,0.09,0.76,0.09,TEAL)
	cbox(Vector3(x,0.708,z),Vector3(w-0.08,0.09,0.96),EDGE)
	cbox(Vector3(x,0.752,z),Vector3(w,0.076,1.03),OAK)
	solid(Vector3(x,0.4,z),Vector3(w,0.8,1.03))

func _chair(id: String,x: float,z: float) -> void:
	cbox(Vector3(x,0.44,z),Vector3(0.66,0.072,0.61),OAK)
	cbox(Vector3(x,0.92,z+0.35),Vector3(0.67,0.22,0.07),OAK)
	for s in [-1,1]:
		box(x+s*0.27,0,z+0.3,0.05,1,0.05,TEAL)
		box(x+s*0.27,0,z-0.29,0.05,0.45,0.05,TEAL)
	solid(Vector3(x,0.42,z),Vector3(0.7,0.84,0.75))
	var a := Alumno.new()
	a.id = id
	a.p = spot(x,z)
	a.position = Vector3(x,0.21,z)
	a.rotation.y = PI
	var g = W.get_parent()
	a.look_data = g.named[id].look_data.duplicate() if g.named.has(id) else preload("res://scripts/centro_dia_sala.gd").TABLE_LOOKS["asuncion"].duplicate()
	a.look_data.erase("carro")
	add_child(a)
	people[id] = a
	_seat_model(a)

func dress_felipe(warm: bool) -> void:
	var a: Alumno = people.felipe
	var wool := preload("res://scripts/lana.gd")
	var base: Dictionary = preload("res://scripts/perchos.gd").LOOK
	var outfit := wool.outfit(base,wool.FATHER) if warm else base.duplicate()
	if a.look_data.top==outfit.top: return
	a.look_data = outfit
	a.get_child(0).free()
	_seat_model(a)

func _seat_model(a: Alumno) -> void:
	var who := Chara.new()
	var model := who.sit(a.look_data,false)
	who.free()
	a.add_child(model)
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		mesh.layers = INDOORS
