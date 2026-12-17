extends "res://scripts/tapizado.gd"
## Walkable showroom sets. +Z leads away from the street door. Keep a clear centre aisle.
const HALF := 7.2
const D := 14.8
const TALL := 4.35
const IVORY := 0xfff3db
const BLUE := 0x28549a
const GOLD := 0xbc8e48
const WALNUT := 0x754528
const OAK := 0xcaa174
const INK := 0x2a292c
const FOREST := 0x21544f
const INDOORS := 1 << 10
const PLANT = preload("res://assets/kebab/mueble_pottedPlant.glb")
const LAMP = preload("res://assets/casa/mueble_lampRoundTable.glb")
var door_out: Vector2
var out_spawn: Vector2
var out_h: float
var in_door: Vector2
var in_spawn: Vector2
var open := false
var cash := false
var wood: int
var accent: int
var bays: Array[Vector2] = []
var exhibits: Array[Node3D] = []
var tags: Array[Label3D] = []
var current_stock := []
var stock_day := -1
const Product = preload("res://scripts/mueble.gd")
const Cat = preload("res://scripts/catalogo_muebles.gd")

func show_stock(ids: Array, sold: Array, day: int) -> void:
	stock_day = day
	if current_stock != ids:
		for node in exhibits:
			remove_child(node)
			node.queue_free()
		exhibits.clear()
		current_stock = ids.duplicate()
		for i in ids.size():
			var p := Product.new()
			add_child(p)
			p.build(ids[i])
			var local := bays[i]-Vector2(position.x,position.z)
			p.position = Vector3(local.x,0.029,local.y)
			exhibits.append(p)
			if tags.size()<=i:
				var tag := _text("",Vector3.ZERO,52,IVORY,0.0058)
				tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				tag.double_sided = false
				tag.outline_size = 16
				tag.layers = INDOORS
				tags.append(tag)
			tags[i].position = p.position+Vector3(0,p.height_m+0.29,0)
	for i in ids.size():
		var unavailable := sold.has(ids[i])
		var tag := tags[i]
		tag.text = Loc.t("mob_sold") if unavailable else "%d €" % Cat.price(ids[i])
		tag.outline_modulate = Parts.col(0x9a3e34 if unavailable else 0x203a46)
		tag.modulate = Parts.col(0xffdfca if unavailable else 0xfff6d5)

func nearest(pp: Vector2) -> int:
	var best := -1
	var distance := 1.58
	for i in current_stock.size():
		var half := Vector2(Cat.cells(current_stock[i]))*0.25
		var gap := ((pp-bays[i]).abs()-half).max(Vector2.ZERO).length()
		if gap<distance:
			best = i
			distance = gap
	return best

func build(world, warehouse: bool, origin: Vector2, at: Vector2, normal: Vector2) -> void:
	W = world
	cash = warehouse
	name = "SalaCashMover" if cash else "SalaAlameda"
	wood = OAK if cash else WALNUT
	accent = BLUE if cash else FOREST
	door_out = at
	out_spawn = at+normal*1.78
	out_h = atan2(normal.x,normal.y)
	in_door = origin+Vector2(0,0.45)
	in_spawn = origin+Vector2(0,2.77)
	level = MapData.height(origin)
	for x in range(-8,9,2):
		for z in range(-1,17,2):
			level = maxf(level,MapData.height(origin+Vector2(x,z)))
	level += 0.1
	position = Vector3(origin.x,level,origin.y)
	W.add_child(self)
	MapData.decks.append(_poly_deck(PackedVector2Array([Vector2(-8,-1),Vector2(8,-1),Vector2(8,16),Vector2(-8,16)]),level))
	var bulbs := StandardMaterial3D.new()
	bulbs.albedo_color = Parts.col(IVORY)
	_mats["lamp"] = _glow(bulbs,1.65)
	_shell()
	_register()
	# Front, middle and back of the exhibition on either side of the main walk.
	if cash:
		_sofa(-4.25,4.52,true)
		_dining(4.23,3.54)
		_media(-4.32,9.21)
		_sofa(4.29,9.14,false)
		_bedroom(-4.36)
		_sideboard(4.29)
	else:
		_dining(-4.25,3.51)
		_reading(4.31,3.58)
		_sofa(-4.22,9.05,true)
		_console(4.32,8.35)
		_sideboard(-4.29)
		_bedroom(4.36)
	_commit()
	for child in get_children():
		if child is VisualInstance3D:
			child.layers = INDOORS

func _block(at: Vector3,size: Vector3,colour) -> void:
	cbox(at,size,colour)
	solid(at,size)

func _shell() -> void:
	var walls := 0xe7e6df if cash else 0xf0dfc4
	box(-HALF,-0.17,0,2*HALF,0.17,D,0xccc6be if cash else 0x95623c)
	box(-HALF,TALL,0,2*HALF,0.15,D,0xeee9dd)
	_block(Vector3(0,2.2,-0.08),Vector3(2*HALF,4.4,0.16),walls)
	_block(Vector3(0,2.2,D+0.08),Vector3(2*HALF,4.4,0.16),walls)
	if cash:
		for i in range(-8,9):
			box(i*0.8,0,0,0.013,0.003,D,0x918e8a)
		for j in 19:
			box(-HALF,0,0.8*j,2*HALF,0.003,0.013,0x918e8a)
	else:
		for i in 48:
			for j in 7:
				var z := j*2.5-(i%3)*0.78
				box(-HALF+i*0.3,0,maxf(0,z),0.294,0.005,minf(D,z+2.49)-maxf(0,z),[0xc08c5f,0xbb8357,0xb07c50,0xc59269,0xb88257][(i*3+j*2)%5])
	for s in [-1,1]:
		var x: float = s*HALF
		_block(Vector3(x+s*0.075,2.2,D/2),Vector3(0.15,4.4,D),walls)
		box(x-0.045,0,0,0.09,0.16,D,wood)
		box(x-0.06,3.54,0,0.12,0.24,D,accent)
		box(x-0.068,3.46,0,0.136,0.049,D,"lamp")
		for j in 3:
			var z := j*4.74+2.99
			var edge: float = x-0.07*s
			_xf = Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(edge,0,z))
			if cash:
				box(-2.01,0.15,0,4.02,3.18,0.06,[0x8895a4,0x747477,0x994234][j])
				box(-1.93,2.48,0.075,3.86,0.5,0.06,BLUE)
				_text((["SOFÁS","SALONES","DORMITORIOS"] if s<0 else ["COMEDORES","RELAX","AUXILIARES"])[j],Vector3(0,2.72,0.16),65,IVORY,0.0051)
			else:
				for k in range(-9,10):
					box(k*0.214,0.17,0,0.135,3.18,0.102,wood if k%2 else 0x895839)
			_art(0,1.64,0.128,1.76,1.1,j+s)
			home()
			_fixture(s*3.86,z)
		for j in [0.82,5.63,10.36]:
			box(x-0.24,0,j,0.48,TALL,0.32,accent if cash else IVORY)
			box(x-0.27,0,j-0.02,0.54,0.19,0.36,wood)
	box(-1.04,0.008,0,2.08,0.014,1.27,accent)
	box(-0.88,0,0.012,1.76,2.47,0.06,INK)
	for j in 2:
		box(-0.82+j*0.84,0.05,0.08,0.79,2.29,0.031,0xabbccc)
		box(-0.82+j*0.84,1.14,0.115,0.79,0.068,0.035,accent)
	for z in [1.32,5.83,10.54,14.23]:
		box(-HALF,TALL-0.16,z,2*HALF,0.16,0.18,0xa7a8aa if cash else WALNUT)
		box(-1.27,TALL-0.186,z,2.54,0.032,0.18,"lamp")
	for z in [4.1,11.23]:
		var light := OmniLight3D.new()
		light.position = Vector3(0,3.83,z)
		light.omni_range = 10
		light.omni_attenuation = 0.59
		light.light_energy = 0.83
		light.light_color = Parts.col(0xfff8f1 if cash else 0xffdec0)
		light.light_cull_mask = INDOORS
		light.shadow_enabled = false
		light.distance_fade_enabled = true
		light.distance_fade_begin = 20
		light.distance_fade_length = 4
		add_child(light)

func _fixture(x: float,z: float) -> void:
	if cash:
		for dx in [-0.38,0.38]:
			box(x+dx,4.219,z-1.42,0.21,0.126,2.84,0xa09d91)
			box(x+dx+0.03,4.204,z-1.35,0.15,0.029,2.7,"lamp")
	elif z>5:
		for j in 3:
			var p := Vector3(x+0.46*cos(j*TAU/3),3.29+0.18*j,z+0.46*sin(j*TAU/3))
			bar(Vector3(x,TALL,z),p,0.019,0.019,GOLD)
			ball(p,0.176,"lamp",1.14)
			drum(p+Vector3.UP*0.13,0.115,0.056,0.098,GOLD)
	else:
		drum(Vector3(x,4.21,z),0.495,0.49,0.14,GOLD)
		drum(Vector3(x,4.18,z),0.443,0.443,0.055,"lamp")

func _register() -> void:
	box(-2.06,0,D-0.13,4.12,3.83,0.13,accent)
	var title := "CASH MOVER" if cash else "ALAMEDA"
	var logo := _text(title,Vector3(0,2.76,D-0.16),84,0xffd24b if cash else IVORY,0.0065)
	logo.rotation.y = PI
	var sub := _text("M U E B L E S" if cash else "D E C O R A C I Ó N",Vector3(0,2.15,D-0.16),50,IVORY,0.0045)
	sub.rotation.y = PI
	_block(Vector3(0,0.51,12.54),Vector3(2.94,1.02,0.78),wood)
	box(-1.55,1.02,12.08,3.1,0.087,0.92,IVORY)
	box(-1.42,0.13,12.09,2.84,0.77,0.065,accent)
	for y in [0.18,0.83]:
		box(-1.44,y,12.01,2.88,0.03,0.022,GOLD)
	box(-0.79,1.107,12.33,0.4,0.04,0.3,INK)
	box(-0.62,1.13,12.41,0.055,0.32,0.04,INK)
	box(-0.915,1.27,12.36,0.66,0.38,0.06,INK)
	for i in 4:
		box(0.32+0.025*i,1.109+i*0.042,12.23,0.52,0.041,0.37,[accent,IVORY,CLAY_RED,wood][i])
	for x in [-1.77,1.77]:
		_kit(PLANT,Vector3(x,0,13.95),1.45)
		solid(Vector3(x,0.57,13.95),Vector3(0.5,1.14,0.5))

const CLAY_RED := 0xb15b3c

func _art(x: float,y: float,z: float,w: float,h: float,palette: int) -> void:
	# A framed landscape in the colours of the room.
	box(x-w/2,y-h/2,z,w,h,0.063,INK if cash else GOLD)
	box(x-w/2+0.051,y-h/2+0.051,z+0.067,w-0.102,h-0.102,0.009,IVORY)
	box(x-w*0.418,y-h*0.38,z+0.078,w*0.836,h*0.76,0.009,0xb6cacc if palette%2==0 else 0xe6bb83)
	if posmod(palette,3)==0:
		slab(oval(x,y,h*0.343,h*0.343,24),z+0.092,0.005,CLAY_RED)
		slab(oval(x+h*0.165,y+h*0.064,h*0.251,h*0.251,24),z+0.099,0.005,IVORY)
		return
	slab(oval(x-w*0.228,y+h*0.145,h*0.135,h*0.135,16),z+0.092,0.005,CLAY_RED)
	for j in 2:
		var low := y-h*0.38
		tri(Vector3(x-w*0.418+j*w*0.31,low,z+0.096+j*0.003),Vector3(x+w*(-0.15+j*0.31),y+h*(0.2-j*0.12),z+0.096+j*0.003),Vector3(x+w*(0.094+j*0.324),low,z+0.096+j*0.003),FOREST if j==0 else 0x9f8050,Vector3.BACK)

func _rug(x: float,z: float,w: float,d: float) -> void:
	box(x-w/2,0.007,z-d/2,w,0.014,d,0x928879 if cash else 0xa86346)
	box(x-w/2+0.067,0.021,z-d/2+0.067,w-0.134,0.002,d-0.134,0xeee1c8)
	box(x-w/2+0.121,0.023,z-d/2+0.121,w-0.242,0.002,d-0.242,0xc0ad96 if cash else 0xe1c999)
	if not cash:
		for j in range(-3,4):
			for k in range(-2,3):
				var side := 0.19 if (k+j)%2==0 else 0.11
				tbox(Transform3D(Basis(Vector3.UP,PI/4).scaled_local(Vector3(side,0.004,side)),Vector3(x+j*w*0.115,0.026,z+k*d*0.15)),0xb78256)

func _sofa(x: float,z: float,sell_sofa: bool) -> void:
	bays.append(spot(x,z if sell_sofa else z-1.73))
	_rug(x,z-1.21,4.05,3.41)
	if sell_sofa:
		_table(x,z-1.73,1.31,0.71,0.435)
		box(x-0.45,0.436,z-1.89,0.4,0.035,0.3,accent)
		box(x-0.44,0.471,z-1.87,0.38,0.028,0.26,IVORY)
		_vase(Vector3(x+0.29,0.44,z-1.77),0.23)
	else:
		# This sample suite frames the daily side table, lamp or footstool.
		var sofa := Product.new()
		add_child(sofa)
		sofa.build("ceniza")
		sofa.position = Vector3(x,0.029,z)
	_kit(PLANT,Vector3(x+signf(x)*2.12,0,z-0.11),1.47)
	solid(Vector3(x+signf(x)*2.12,0.48,z-0.11),Vector3(0.51,0.96,0.51))

func _table(x: float,z: float,w: float,d: float,h: float) -> void:
	for s in [-1,1]:
		for t in [-1,1]:
			var p := Vector3(x+s*(w/2-0.09),0,z+t*(d/2-0.09))
			bar(p,p+Vector3(-s*0.07,h-0.05,-t*0.07),0.067,0.067,wood if cash else GOLD)
	box(x-w/2,h-0.064,z-d/2,w,0.064,d,wood)
	solid(Vector3(x,h/2,z),Vector3(w,h,d))

func _dining(x: float,z: float) -> void:
	bays.append(spot(x-signf(x)*0.84,z-0.792))
	_rug(x,z,3.98,3.02)
	_table(x,z,2.61,1.05,0.78)
	for s in [-1,1]:
		for i in range(-1,2):
			drum(Vector3(x+i*0.84,0.782,z+s*0.34),0.126,0.14,0.019,IVORY)
			if s==-1 and i==-signf(x):
				continue
			var cx := x+i*0.84
			var cz: float = z+s*0.792
			for dx in [-0.17,0.17]:
				for dz in [-0.17,0.17]:
					box(cx+dx,0.025,cz+dz,0.044,0.44,0.044,wood)
			_pad(Vector3(cx,0.46,cz),Vector3(0.498,0.102,0.49),0x6a7480 if cash else FOREST)
			_pad(Vector3(cx,0.75,cz+s*0.21),Vector3(0.491,0.59,0.11),0x6a7480 if cash else FOREST,s*0.1)
			solid(Vector3(cx,0.52,cz),Vector3(0.5,1.04,0.5))
	_vase(Vector3(x,0.78,z),0.41)

func _reading(x: float,z: float) -> void:
	bays.append(spot(x-1.04,z+0.31))
	drum(Vector3(x,0.008,z),1.78,1.78,0.014,0x9d613d,36)
	drum(Vector3(x,0.022,z),1.69,1.69,0.008,0xe1c999,36)
	var cx: float = x+1.04
	var yaw: float = PI+0.39
	_xf = Transform3D(Basis(Vector3.UP,yaw),Vector3(cx,0,z+0.31))
	drum(Vector3(0,0.031,0),0.364,0.31,0.259,GOLD)
	_pad(Vector3(0,0.41,0),Vector3(1.01,0.253,0.969),0xb96945)
	_pad(Vector3(0,0.826,-0.36),Vector3(0.98,0.865,0.244),0xc47a53,-0.15)
	_pad(Vector3(0,0.752,-0.124),Vector3(0.58,0.423,0.18),IVORY,-0.31)
	for dx in [-0.452,0.452]:
		_pad(Vector3(dx,0.597,0.04),Vector3(0.18,0.439,0.814),0xc47a53)
	home()
	solid(Vector3(cx,0.59,z+0.31),Vector3(1.07,1.18,1.01),yaw)
	var p := Vector3(x,0.03,z-0.42)
	drum(p,0.254,0.144,0.516,GOLD)
	drum(p+Vector3.UP*0.516,0.444,0.444,0.061,IVORY,24)
	_vase(p+Vector3.UP*0.579,0.281)
	solid(p+Vector3.UP*0.28,Vector3(0.77,0.57,0.77))

func _console(x: float,z: float) -> void:
	bays.append(spot(x,z+0.26))
	_rug(x,z,3.93,2.87)
	# A fluted two-sided screen, display console and sample of the ceramic collection.
	_block(Vector3(x,1.09,z+0.78),Vector3(3.21,2.18,0.17),0xb99068)
	for i in 35:
		box(x-1.566+i*0.091,0,z+0.635,0.053,2.17,0.064,wood)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(x,0,z+0.628))
	for i in 3:
		_art((i-1)*0.875,1.644,0,0.799,0.844,i)
	home()
	_kit(PLANT,Vector3(x+1.79,0,z-0.55),1.64)
	solid(Vector3(x+1.79,0.53,z-0.55),Vector3(0.48,1.06,0.48))

func _media(x: float,z: float) -> void:
	bays.append(spot(x,z-1.69))
	_rug(x,z-1.38,3.89,2.68)
	_block(Vector3(x,0.31,z),Vector3(3.76,0.62,0.56),wood)
	for j in 4:
		box(x-1.84+j*0.93,0.085,z-0.3,0.91,0.488,0.033,0xeee1ca if j%2 else wood)
	box(x-1.78,0.62,z+0.21,3.56,1.82,0.065,0x67503f if cash else FOREST)
	for s in [-1,1]:
		var xx: float = x+s*1.46
		for j in 5:
			box(xx-0.34,0.63+0.435*j,z-0.19,0.68,0.063,0.44,wood)
			if j%2==0:
				for k in 6:
					box(xx-0.268+0.084*k,0.694+0.435*j,z-0.13,0.075,0.215+0.027*(k%4),0.24,[0xe7ceb1,accent,0xad6e49,0x657377][(k+j)%4])
			else:
				_vase(Vector3(xx,0.694+0.435*j,z),0.3)
		for dx in [-0.342,0.295]:
			box(xx+dx,0.62,z-0.22,0.052,1.793,0.48,wood)
	box(x-1.12,2.37,z-0.18,2.24,0.064,0.415,wood)
	box(x-0.909,0.86,z-0.079,1.818,1.05,0.12,INK)
	box(x-0.848,0.916,z-0.084,1.696,0.944,0.01,0x253342)
	box(x-0.25,0.637,z-0.092,0.5,0.23,0.096,INK)

func _bedroom(x: float) -> void:
	bays.append(spot(x,13.28))
	box(x-2.37,0,D-0.08,4.74,3.69,0.079,0x85352e if cash else 0xd8bc90)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(x,0,D-0.084))
	_art(0,2.51,0.01,1.85,1.08,1)
	home()
	_rug(x,13.1,4.15,2.98)
	for s in [-1,1]:
		var xx: float = x+s*1.615
		_block(Vector3(xx,0.33,14.14),Vector3(0.721,0.66,0.617),wood)
		for j in 2:
			box(xx-0.33,0.074+0.28*j,13.802,0.65,0.263,0.035,IVORY)
			box(xx-0.12,0.213+0.28*j,13.762,0.244,0.027,0.041,GOLD)
		_kit(LAMP,Vector3(xx,0.664,14.12),0.541)

func _sideboard(x: float) -> void:
	bays.append(spot(x,12.27))
	_block(Vector3(x,0.52,14.17),Vector3(3.42,1.04,0.79),wood)
	box(x-1.75,1.04,13.74,3.5,0.064,0.86,IVORY)
	for j in 6:
		box(x-1.683+j*0.56,0.114,13.74,0.54,0.85,0.044,accent)
		box(x-1.42+j*0.56,0.42,13.697,0.033,0.26,0.06,GOLD)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3(x,0,D))
	slab(oval(0,2.21,1,1,36),0.109,0.075,GOLD)
	slab(oval(0,2.21,0.924,0.924,36),0.12,0.012,0x96a8ac)
	home()
	_vase(Vector3(x-1.19,1.108,14.12),0.57)
	_kit(LAMP,Vector3(x+1.23,1.108,14.16),0.72)
	_rug(x,12.38,3.83,2.03)

func _vase(at: Vector3,h: float) -> void:
	drum(at,h*0.24,h*0.34,h*0.47,IVORY)
	drum(at+Vector3.UP*h*0.47,h*0.34,h*0.135,h*0.37,IVORY)
	drum(at+Vector3.UP*h*0.84,h*0.135,h*0.135,h*0.16,GOLD)

func _kit(scene: PackedScene,at: Vector3,tall: float) -> void:
	# Reuse the CC0 house lamps and palms already shipped with the game.
	var model := scene.instantiate() as Node3D
	var bounds := AABB()
	var holder := Node3D.new()
	add_child(holder)
	holder.add_child(model)
	for node in model.find_children("*","MeshInstance3D",true,false):
		node.layers = INDOORS
		var xf: Transform3D = holder.global_transform.affine_inverse()*node.global_transform
		var ab: AABB = xf*node.get_aabb()
		bounds = ab if not bounds.has_volume() else bounds.merge(ab)
	if bounds.size.y>0:
		holder.scale = Vector3.ONE*(tall/bounds.size.y)
		holder.position = at-holder.scale*(bounds.get_center()-Vector3.UP*bounds.size.y*0.5)
