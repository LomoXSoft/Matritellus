extends Node3D
## A single pocket item, centred at its grip. No catalogue or meshes are loaded at startup.
const P = preload("res://scripts/parts.gd")
const Food = {
	# Kenney Food Kit (CC0), shared with Kebab Luis. Name, longest side in metres, pose in degrees.
	"m_queso":["cheese_cut",0.39,Vector3(48,0,-12)],
	"m_berenjena":["eggplant",0.44,Vector3(0,0,-22)],
	"m_polo":["popsicle",0.47,Vector3(0,90,8)],
	"m_sandia":["watermelon",0.47,Vector3(0,90,-18)],
	"m_rosquillas":["donut",0.36,Vector3(70,0,0)],
	"m_tomate":["tomato",0.30,Vector3.ZERO],
	"m_cebolla":["onion",0.32,Vector3.ZERO],
	"m_naranja":["orange",0.30,Vector3.ZERO],
	"m_pimientos":["paprika",0.33,Vector3.ZERO],
	"m_helado":["ice_cream",0.44,Vector3.ZERO],
	"m_sarten":["frying_pan",0.55,Vector3(30,75,0)],
	"m_olla":["pot",0.48,Vector3(0,90,0)],
	"m_te":["cup_tea",0.36,Vector3(0,90,0)],
	"m_bacalao":["fish",0.46,Vector3(0,90,0)],
	"m_pollo":["turkey",0.46,Vector3.ZERO],
	"m_chorizo":["sausage",0.42,Vector3(0,90,0)],
	"gaseosa":["soda_bottle",0.48,Vector3.ZERO],
	"bocata":["sub",0.46,Vector3(0,90,0)],
	"kebab":["taco",0.42,Vector3(0,90,0)],
	"m_bocachorizo":["sub",0.46,Vector3(0,90,0)],
	"m_lomo":["sub",0.46,Vector3(0,90,0)],
	"m_panceta":["sub",0.46,Vector3(0,90,0)],
	"pollo":["turkey",0.46,Vector3.ZERO],
	"m_manzana":["apple",0.31,Vector3.ZERO],
	"m_platano":["banana",0.38,Vector3(5,90,10)],
	"m_uvas":["grapes",0.39,Vector3.ZERO],
	"m_fresa":["strawberry",0.28,Vector3.ZERO],
	"m_zanahoria":["carrot",0.4,Vector3(0,0,-38)],
	"m_champi":["mushroom",0.3,Vector3.ZERO],
	"m_miel":["honey",0.35,Vector3.ZERO],
	"m_aceite":["bottle_oil",0.44,Vector3.ZERO],
	"m_barra":["loaf_baguette",0.49,Vector3(28,0,20)],
	"m_cruasan":["croissant",0.38,Vector3(62,0,-12)],
	"m_tableta":["chocolate",0.39,Vector3(65,0,15)],
	"m_magdalena":["muffin",0.31,Vector3.ZERO],
	"m_piruleta":["lollypop",0.39,Vector3(0,90,-14)],
	"m_fritas":["fries",0.36,Vector3.ZERO],
	"m_pincho":["skewer",0.46,Vector3(10,0,31)],
	"m_mortero":["mortar",0.38,Vector3.ZERO],
	"m_rodillo":["rollingPin",0.48,Vector3(0,0,24)],
}
const MINIATURES := {
	"m_libros":["rocas/mueble_books",0.40,Vector3(10,20,0)],
	"m_bolido":["vehiculos/race",0.45,Vector3(14,67,0)],
	"m_tractor":["vehiculos/tractor-shovel",0.47,Vector3(10,66,0)],
}
const PASTIMES := ["m_patito","m_pinceles","m_cuaderno","m_consola","m_raqueta","m_pala","m_baraja","m_domino"]
const DRINKS := ["roster","cafe","vino","m_chocolate","m_horchata"]
const SMALL := ["m_geranio","m_albahaca","m_claveles","m_cactus","m_pelota","m_oso","m_muneca"]
var extent := Vector3.ZERO
var wrapped := false

func _piece(base: Node3D, kind: String, tint: int, at: Vector3, dims: Vector3) -> MeshInstance3D:
	var mesh := P.part(kind,tint,at,dims)
	base.add_child(mesh)
	return mesh

func _wrap(base: Node3D, id: String) -> void:
	wrapped = true
	var inks: Array = [[0xad304d,0xffcb58],[0x226869,0xffdd9b],[0x344995,0xff887d]][posmod(id.hash(),3)]
	_piece(base,"box",inks[0],Vector3.ZERO,Vector3(0.35,0.25,0.29))
	_piece(base,"box",inks[0],Vector3.UP*0.117,Vector3(0.368,0.065,0.31))
	_piece(base,"box",inks[1],Vector3.UP*0.012,Vector3(0.052,0.283,0.314))
	_piece(base,"box",inks[1],Vector3.UP*0.012,Vector3(0.373,0.284,0.048))
	for s in [-1,1]:
		var loop := _piece(base,"ring",inks[1],Vector3(0.057*s,0.196,0),Vector3(0.074,0.079,0.036))
		loop.rotation = Vector3(PI*0.5,0,s*0.44)
	_piece(base,"ball",inks[1],Vector3.UP*0.17,Vector3(0.038,0.03,0.03))

func _drink(base: Node3D, id: String) -> void:
	if id=="roster":
		preload("res://scripts/jovenes.gd")._can(base)
	elif id in ["m_chocolate","m_horchata"]:
		# The market serves thick hot chocolate, with a spoon that stands upright.
		var hot := id=="m_chocolate"
		var r := 0.145 if hot else 0.108
		var h := 0.22 if hot else 0.31
		_piece(base,"cyl",0xfff7dc,Vector3.ZERO,Vector3(r,h,r))
		_piece(base,"cyl",0x3677a0,Vector3.UP*0.015,Vector3(r+0.002,0.038,r+0.002))
		_piece(base,"cyl",0x5c2a15 if hot else 0xead8b4,Vector3.UP*h*0.5,Vector3(r-0.014,0.004,r-0.014))
		if hot:
			_piece(base,"ring",0xfff7dc,Vector3(0.145,0,0),Vector3(0.088,0.095,0.089)).rotation.x = PI/2
			_piece(base,"box",0xbcc5cc,Vector3(-0.06,0.17,0),Vector3(0.026,0.16,0.014)).rotation.z = 0.2
		else:
			_piece(base,"cyl",0xe04436,Vector3(-0.03,0.20,0),Vector3(0.013,0.14,0.013)).rotation.z = 0.25
	elif id=="vino":
		_piece(base,"box",0x7a1f3d,Vector3.ZERO,Vector3(0.23,0.37,0.16))
		_piece(base,"box",0xffedcd,Vector3.UP*0.04,Vector3(0.232,0.136,0.162))
		_piece(base,"cyl",0xf4eee2,Vector3(0.055,0.203,0),Vector3(0.04,0.036,0.04))
		for p in [Vector3(-0.02,0.046,0.082),Vector3(0.02,0.046,0.082),Vector3(0,0.011,0.082)]:
			_piece(base,"ball",0x7a1f3d,p,Vector3(0.023,0.023,0.009))
	else:
		_piece(base,"cyl",0xf6e6c6,Vector3.ZERO,Vector3(0.102,0.285,0.102))
		_piece(base,"cyl",0x97502a,Vector3.ZERO,Vector3(0.106,0.136,0.106))
		_piece(base,"cyl",0x302529,Vector3.UP*0.145,Vector3(0.119,0.028,0.119))
		_piece(base,"cyl",0x302529,Vector3.UP*0.165,Vector3(0.104,0.021,0.104))
		_piece(base,"ball",0xffe6af,Vector3(0,0,0.105),Vector3(0.029,0.043,0.007)).rotation.z = -0.5

# Games and hobbies use the same pieces as the neighbours' activities.
func _pastime(base: Node3D, id: String) -> void:
	match id:
		"m_patito":
			var pond = preload("res://scripts/estanque_patos.gd").new()
			var duck := pond.duck(2,false)
			pond.free()
			duck.rotation.y = -0.75
			base.add_child(duck)
		"m_pinceles":
			for i in [-1,0,1]:
				var brush := preload("res://scripts/caballete_chiki.gd").paintbrush()
				brush.rotation.z = -i*0.25
				brush.position = Vector3(i*0.044,0,0)
				base.add_child(brush)
			_piece(base,"cyl",0xc24236,Vector3.UP*0.04,Vector3(0.085,0.12,0.05))
		"m_cuaderno":
			preload("res://scripts/jovenes.gd")._notes(base)
			P.merge_under(base)
		"m_consola":
			var console := preload("res://scripts/heredia.gd").handheld()
			console.rotation.y = PI
			base.add_child(console)
			for side in [-1,1]:
				var at := Vector3(side*0.239,side*-0.052,0.044)
				_piece(base,"cyl",0x21314a,at,Vector3(0.034,0.018,0.034)).rotation.x = PI/2
				for sign_y in [-1,1]:
					_piece(base,"ball",0x21314a,Vector3(at.x,-at.y+sign_y*0.021,at.z),Vector3.ONE*0.013)
			P.merge_under(base)
		"m_raqueta","m_pala":
			var racket := preload("res://scripts/tenis.gd").racket(0x21979a) if id=="m_raqueta" else preload("res://scripts/pintas_viuda.gd").racket()
			racket.rotation.z = -0.39
			base.add_child(racket)
		"m_baraja":
			# As de oros on top of a pack with the red back used at the centre.
			_piece(base,"box",0xa43e34,Vector3.ZERO,Vector3(0.23,0.335,0.09))
			_piece(base,"box",0xfff3d9,Vector3.BACK*0.008,Vector3(0.222,0.327,0.087))
			for y in [-0.126,0.126]:
				_piece(base,"box",0xa43e34,Vector3(0,y,0.052),Vector3(0.174,0.012,0.005))
			for layer in [[0xac6026,0.085],[0xe7ae4c,0.072],[0xf7d077,0.045]]:
				_piece(base,"cyl",layer[0],Vector3(0,0,0.054),Vector3(layer[1],0.014-layer[1]*0.1,layer[1])).rotation.x = PI/2
			P.merge_under(base)
		"m_domino":
			_piece(base,"box",0x714026,Vector3.ZERO,Vector3(0.385,0.25,0.107))
			for col in [-1,0,1]:
				_piece(base,"box",0xfff3d9,Vector3(col*0.115,0,0.045),Vector3(0.107,0.214,0.05))
				_piece(base,"box",0x362b26,Vector3(col*0.115,0,0.071),Vector3(0.09,0.007,0.005))
				for side in [-1,1]:
					var count: int = 2+col if side<0 else 3-col
					for i in count:
						var x := 0.0 if count==1 or (count==3 and i==2) else (0.024 if i%2 else -0.024)
						var y := 0.0 if count==1 or (count==3 and i==2) else (0.024 if i in [1,2] else -0.024)
						_piece(base,"ball",0x251e23,Vector3(col*0.115+x,0.054*side+y,0.07),Vector3.ONE*0.011)
			P.merge_under(base)

func _asset(base: Node3D, file: String, pose: Vector3) -> Node3D:
	var path := "res://assets/%s.glb" % file
	var scene := load(path) as PackedScene if ResourceLoader.exists(path) else null
	if scene==null: return null
	var model := scene.instantiate() as Node3D
	model.rotation_degrees = pose
	base.add_child(model)
	return model

func build(id: String) -> void:
	var base := Node3D.new()
	add_child(base)
	var span := 0.41
	if id in DRINKS:
		_drink(base,id)
		if id=="cafe": span = 0.35
		P.merge_under(base)
	elif id=="m_agua":
		# The blue and orange toy from the market.
		_piece(base,"box",0x258cd9,Vector3.ZERO,Vector3(0.31,0.10,0.10))
		_piece(base,"box",0x258cd9,Vector3(0.084,-0.096,0),Vector3(0.087,0.15,0.076)).rotation.z = 0.22
		_piece(base,"ball",0xff9030,Vector3(0.05,0.066,0),Vector3(0.125,0.058,0.06))
		_piece(base,"cyl",0xff9030,Vector3(-0.172,0,0),Vector3(0.044,0.052,0.044)).rotation.z = PI/2
		_piece(base,"ring",0x2257a1,Vector3(0,-0.047,0),Vector3(0.054,0.055,0.045)).rotation.x = PI/2
		P.merge_under(base)
		span = 0.42
	elif id in SMALL:
		var piece = preload("res://scripts/mueble.gd").new()
		piece.build(id,false)
		piece.rotation.y = PI
		base.add_child(piece)
		span = 0.38 if id=="m_pelota" else 0.47
	elif id in PASTIMES:
		_pastime(base,id)
		if id in ["m_raqueta","m_pala"]: span = 0.51
		if id in ["m_patito","m_domino","m_baraja","m_cuaderno"]: span = 0.36
	elif id in Food or id in MINIATURES:
		var info: Array = Food[id] if id in Food else MINIATURES[id]
		var file: String = "kebab/comida_"+info[0] if id in Food else info[0]
		var model := _asset(base,file,info[2])
		span = info[1]
		if id=="m_mortero" and model!=null:
			var pestle := _asset(base,"kebab/comida_mortar_pestle",Vector3(0,0,-28))
			if pestle!=null: pestle.position = Vector3(0.017,0.076,0.0)
	if base.get_child_count()==0:
		_wrap(base,id)
		P.merge_under(base)
	# Measure after orienting each item. Contacts on a thin bar differ from those on a pot.
	var bounds := AABB()
	for part in base.find_children("*","MeshInstance3D",true,false):
		part.layers = 1
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var b: AABB = part.get_aabb()
		var node = part
		while node!=base:
			b = node.transform*b
			node = node.get_parent()
		bounds = bounds.merge(b) if bounds.has_volume() else b
	var k := span/maxf(0.001,bounds.size[bounds.size.max_axis_index()])
	base.scale = Vector3.ONE*k
	base.position = -bounds.get_center()*k
	extent = bounds.size*k
