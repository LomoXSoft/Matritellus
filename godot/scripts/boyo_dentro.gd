extends "res://scripts/chinos_dentro.gd"

# La cámara de Entradas consulta las dimensiones del script de esta sala.
const SHOP_W := HALF
const SHOP_D := D
const SHOP_H := TALL
const TEAL := 0x156958
const BERRY := 0xa43c4b

func _counter() -> void:
	box(-3.36,0,1.26,.76,.9,2.93,TEAL)
	box(-3.4,.9,1.22,.84,.062,3.01,0xecc686)
	box(-4.8,0,3.56,1.44,.95,.63,WOOD)
	solid(Vector3(-2.98,.5,2.725),Vector3(.78,1,2.95))
	solid(Vector3(-4.08,.5,3.87),Vector3(1.44,1,.63))
	for i in 16:
		box(-2.6,.06,1.31+i*.18,.022,.78,.158,0xac7340)
	# Caja, rollo de tiques y botes de caramelos.
	box(-3.19,.97,2.1,.52,.21,.42,0xc3b7a3)
	box(-3.11,1.18,2.15,.22,.14,.32,0x35423e)
	box(-2.88,1.21,2.19,.01,.076,.24,0x73c688)
	box(-3.08,1.32,2.22,.018,.13,.16,0xfffcde)
	for i in 3:
		drum(Vector3(-2.82,.97,1.47+.235*i),.093,.082,.235,[RED,GOLD,TEAL][i],10)
		drum(Vector3(-2.82,1.2,1.47+.235*i),.09,.09,.04,0xe7d8bd,10)
	for j in 3:
		box(-3.25,.97+j*.09,3.49,.47,.085,.38,[BERRY,TEAL,GOLD][j])
	box(-4.76,1.72,1.55,.055,.83,2.52,0x232327)
	_words("B O Y O",Vector3(-4.68,2.27,2.8),PI/2,80,RED,.0056)
	_words("ARTÍCULOS DE 100, 300 Y MÁS",Vector3(-4.68,1.943,2.8),PI/2,35,GOLD,.0041)
	# El reloj de la anécdota lleva años parado a las cinco menos cinco.
	var center := Vector3(-4.78,2.22,4.24)
	_xf = Transform3D(Basis(Vector3.BACK,-PI/2),center)
	drum(Vector3.ZERO,.219,.219,.066,TEAL,24)
	drum(Vector3(0,.067,0),.199,.199,.014,0xfaf2d4,24)
	_xf = Transform3D.IDENTITY
	for angle in [-PI/6,PI*.82]:
		var hand := Vector3(0,cos(angle),-sin(angle))
		bar(center+Vector3(.094,0,0),center+Vector3(.094,0,0)+hand*(.19 if angle<0 else .13),.016,.016,0x293334)
	_words("CAJA",Vector3(-2.55,.5,2.71),PI/2,59,0xfff0cf,.0047)

func _aisles() -> void:
	# Los estantes bajos dejan al tendero a la vista desde el fondo.
	for x in [-4.78,4.27]:
		var start := 4.65 if x<0 else 1.24
		var length := 12.6-start
		var front: float = x+.055 if x<0 else x+.47
		for i in 5:
			var y := .14+i*.401
			box(x,y-.05,start,.51,.05,length,TEAL if i%2 else 0xe7c695)
			_goods(Vector3(front,y,start+.02),Vector3(0,0,1),length-.1,.38,.35)
		for j in 5:
			box(x,0,start+j*length*.25,.5,2.07,.04,0xd1b384)
		solid(Vector3(x+.25,1,start+length*.5),Vector3(.55,2,length))
		_words("FERRETERÍA   ·   MERCERÍA" if x<0 else "ALIMENTACIÓN   ·   REGALOS",Vector3(-4.71 if x<0 else 4.71,2.29,8),PI/2 if x<0 else -PI/2,61,TEAL,.0045)
	for z in [4.87,8.95]:
		box(-.53,0,z,1.3,.85,2.46,0xd2a76b)
		box(-.57,.82,z-.04,1.38,.096,2.54,BERRY)
		solid(Vector3(.12,.48,z+1.23),Vector3(1.4,.99,2.56))
		for j in 4:
			for i in 2:
				var p := Vector3(-.2+i*.64,1.11,z+.32+j*.58)
				if z<6:
					ball(p,.218,_tint(),1,12,8)
					ball(p-Vector3(0,0,.171),.087,0xffe6aa,1,8,4)
				else:
					for k in 3:
						box(p.x-.26,.92+k*.091,p.z-.22,.52,.09,.45,_tint())
		_words("BALONES" if z<6 else "TEXTIL",Vector3(.12,.55,z-.032),PI,48,0x372b22,.0044)
	for i in 20:
		box(-4.8+i*.48,2.71,13.43,.48,.34,.56,TEAL if i%2 else BERRY)

func _fridge() -> void:
	pass

func _back() -> void:
	box(-4.65,0,13.47,9.3,1.92,.5,0xa37645)
	for j in 4:
		box(-4.64,.15+j*.43,13.02,9.28,.04,.48,TEAL)
		_goods(Vector3(-4.56,.2+j*.43,13.04),Vector3.RIGHT,9.12,.34,.37)
	solid(Vector3(0,1,13.47),Vector3(9.32,2,1.0))
	_words("BAZAR   ·   CÁ BOYO   ·   HOGAR",Vector3(0,2.31,13.74),PI,84,TEAL,.0047)
