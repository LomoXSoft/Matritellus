extends "res://scripts/mueble.gd"
## The loose contents of casa_dentro and casa_estado, built around their own
## centres. Keep the original kit, finishes and proportions at every angle.
var finishes
var lamp: Node3D                     # the bedside table's: it moves to the corner when something else stands there

func make_room(shared: bool) -> void:
	if lamp!=null:
		lamp.position = Vector3(-0.12,0.55,0.12) if shared else Vector3(0,0.55,-0.02)

func _material(key) -> Material:
	return finishes._material(key)

func furnish(home,id: String,uid: int) -> void:
	sku = id
	finishes = home.estados[0]
	var size: Vector3 = Cat.Home.INFO[id][2]
	var w := size.x
	var d := size.z
	height_m = size.y
	match sku:
		"heredada":
			if home._prop(self,"mueble_bedDouble",Vector3(0,0,-0.02),0,0,d)==Vector2.ZERO:
				box(-w/2,0,-d/2,w,0.42,d,0x8a6a48)
				box(-w/2+0.04,0.42,-d/2+0.04,w-0.08,0.12,d-0.08,0xf4f4f4)
			bed = true
			for x in [-0.41,0.41]:
				places.append(Vector3(x,0.61,0.65))
		"armario":
			for x in [-0.475,0.475]:
				if home._prop(self,"mueble_bookcaseClosedDoors",Vector3(x,0,-0.02),2.05,PI)==Vector2.ZERO:
					box(x-0.47,0,-0.3,0.94,2.05,0.6,0x8a6a48)
			box(-0.97,2.065,-0.365,1.94,0.06,0.66,0x8a7a5e)
		"mesilla":
			home._prop(self,"mueble_cabinetBedDrawerTable",Vector3(0,0,-0.02),0.55,PI)
			if home._prop(self,"mueble_lampRoundTable",Vector3(0,0.55,-0.02),0.42,PI)!=Vector2.ZERO:
				lamp = get_child(get_child_count()-1)
		"pie_cama":
			home._prop(self,"mueble_rugRounded",Vector3.ZERO,0,0,1.6)
		"alfombra_azul","alfombra_roja","alfombrilla":
			box(-w/2,0,-d/2,w,0.012,d,{"alfombra_azul":0x3a5a8a,"alfombra_roja":0x8a3a2a,"alfombrilla":0x3a7ab8}[id])
		"silla_casa":
			for x in [-0.19,0.19]:
				box(x-0.02,0,-0.19,0.04,0.44,0.04,0x7a5232)
				box(x-0.02,0,0.15,0.04,0.92,0.04,0x7a5232)
			box(-0.21,0.44,-0.21,0.42,0.04,0.4,0xd9c27a)
			for y in [0.62,0.8]:
				box(-0.19,y,0.155,0.38,0.06,0.025,0x7a5232)
			places.append(Vector3(0,0.48,-0.15))
		"mesa_casa","comedor","mesa_salon","mesa_estudio","escritorio":
			for x in [-1,1]:
				for z in [-1,1]:
					box(x*(w/2-0.06)-0.03,0,z*(d/2-0.06)-0.03,0.06,height_m,0.06,0x7a5232)
			box(-w/2,height_m-0.05,-d/2,w,0.05,d,0x8a6240)
			if id=="comedor":
				box(-0.7,0.762,-0.4,1.4,0.008,0.8,0xe8dcc0)
			if id=="escritorio":
				box(-0.4,0.76,-0.15,0.8,0.012,0.5,0xf6f4ee)
				box(0.5,0.76,0.08,0.12,0.3,0.12,0x2a5a8a)
				ball(Vector3(0.56,1.12,0.14),0.12,"luz",0.8,8,4)
		"maceta":
			var tall := 1.2 if uid==-39 else (1.1 if uid==-31 else 1.0)
			drum(Vector3.ZERO,0.15,0.2,0.36,0xb0623a,10)
			for k in 5:
				var a := TAU*k/5.0
				ball(Vector3(cos(a)*0.16,tall*(0.4+0.1*(k%2))+0.36,sin(a)*0.16),0.2,0x3f7a3a,1.3,7,4)
			ball(Vector3(0,0.36+tall*0.7,0),0.22,0x4a8a44,1.3,7,4)
		"nevera":
			box(-0.34,0,-0.33,0.68,1.85,0.66,0xe8eaec)
			box(-0.3,1.15,-0.35,0.6,0.012,0.02,0x9a9da0)
		"platos":
			box(-0.75,0,-0.225,1.5,0.95,0.45,0x7a5232)
			box(-0.75,0.95,-0.175,1.5,1.0,0.4,0x8a6240)
			for k in 3:
				box(-0.7,1.1+k*0.3,-0.19,1.4,0.2,0.02,0xf4f1ea)
		"sofa_casa":
			box(-1.1,0,-0.45,2.2,0.42,0.9,0x6a7a4a)
			box(-1.1,0.42,0.2,2.2,0.5,0.25,0x6a7a4a)
			for x in [-1.1,0.88]:
				box(x,0.42,-0.45,0.22,0.25,0.9,0x5a6a3e)
			for x in [-0.475,0.475]:
				box(x-0.425,0.42,-0.4,0.85,0.12,0.6,0x7a8a58)
				places.append(Vector3(x,0.54,-0.24))
		"butaca_casa":
			box(-0.45,0,-0.4,0.9,0.4,0.8,0xb8683e)
			box(-0.45,0.4,0.2,0.9,0.5,0.2,0xb8683e)
			places.append(Vector3(0,0.4,-0.19))
		"tele_casa":
			box(-0.9,0,-0.22,1.8,0.5,0.45,0x5a3a26)
			box(-0.65,0.5,0.02,1.3,0.75,0.06,0x1a1a1c)
			box(-0.61,0.54,0.014,1.22,0.67,0.004,"pantalla")
		"libreria":
			box(-0.8,0,-0.16,1.6,1.9,0.32,0x7a5232)
			for k in 4:
				for b in 7:
					box(-0.74+b*0.21,0.12+k*0.45,-0.175,0.16,0.3,0.2,[0x8a2a2a,0x2a5a8a,0x3a7a4a,0xc9a23a,0x5a3a6a,0xe8dcc0,0x2a2a30][(b+k)%7])
		"baul_casa":
			box(-0.6,0,-0.25,1.2,0.55,0.5,0x6f4a2c)
	_commit()
	home._indoors(self)
	_make_body(w,d)
