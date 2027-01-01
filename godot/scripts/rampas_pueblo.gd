extends RefCounted
## Sloping decks in local +Z. One shared mesh per design, a single convex
## collider per site. The profile read by the bikes is the one the car drives on.
const Parts = preload("res://scripts/parts.gd")
const IRON := 0x384044
const RUBBER := 0x272528
const ZINC := 0xb5b8ae
const WHITE := 0xfff0cc
const RED := 0xb82e20
const AMBER := 0xf6a725
var _meshes := {}

func _box(root: Node3D, colour: int, x: float, y: float, z: float, w: float, h: float, l: float) -> MeshInstance3D:
	var piece := Parts.part("box",colour,Vector3(x,y,z),Vector3(w,h,l))
	root.add_child(piece)
	return piece

func _wheel(root: Node3D, side: int, x: float, z: float, r: float, colour: int) -> void:
	for ring in [[RUBBER,r,0.31],[colour,r*.62,.34],[IRON,r*.27,.37]]:
		var tyre := Parts.part("cyl",ring[0],Vector3(x*side,r,z),Vector3(ring[1],ring[2],ring[1]))
		tyre.rotation.z = PI/2.0
		root.add_child(tyre)

func _farm(root: Node3D, bed: Node3D, run: float, height: float, paint: int) -> void:
	# Common drawbar and hitch with the oil run. Open rear gate, pressed
	# steel panels, worn tracks, twin axles and the raised hydraulic jack.
	_box(root,IRON,0,.51,1.66,1.94,.18,4.0)
	_box(root,IRON,0,.53,4.71,.15,.13,2.08)
	root.add_child(Parts.part("ball",ZINC,Vector3(0,.53,5.75),Vector3.ONE*.10))
	for side in [-1,1]:
		_box(root,IRON,side*.54,.53,4.28,.11,.14,2.46).rotation.y = -side*.49
		for z in [1.32,2.38]:
			_wheel(root,side,1.19,z,.46,WHITE)
		_box(root,paint,side*1.21,.98,1.87,.45,.08,2.16)
		_box(root,RUBBER,side*1.21,.66,.80,.36,.59,.05)
		var lift := height*.895-.61
		root.add_child(Parts.part("cyl",ZINC,Vector3(side*.71,.53+lift*.5,3.0),Vector3(.058,lift,.058)))
		root.add_child(Parts.part("cyl",paint,Vector3(side*.71,.53+lift*.24,3.0),Vector3(.095,lift*.52,.095)))
	_box(bed,0x806344,0,-.045,0,3,.09,run)
	_box(bed,paint,0,-.018,-run*.5+.54,3,.052,1.08)
	for i in 4:
		_box(bed,IRON,0,.016,-run*.5+.14+i*.25,2.98,.023,.049)
	for side in [-1,1]:
		_box(bed,0x594634,side*.79,.004,.54,.39,.01,run-1.10)
		_box(bed,0x9d805e,side*.84,.011,.54,.053,.008,run-1.10)
		var x: float = side*1.45
		_box(bed,paint,x,.24,.54,.08,.54,run-1.08)
		_box(bed,IRON,x,.53,.54,.11,.055,run-1.02)
		for i in 6:
			var z: float = -run*.5+1.12+(run-1.17)*i/5.0
			_box(bed,paint,x,.22,z,.105,.69,.095)
			_box(bed,AMBER,side*1.508,.19,z,.018,.072,.077)
		_box(bed,ZINC,x,.29,-run*.5+1.06,.105,.49,.032)
		_box(bed,RED,x,.37,-run*.5+1.033,.11,.16,.025)
		for i in 6:
			_box(bed,WHITE if i%2 else RED,side*1.31,.016,-run*.5+.095+i*.175,.31,.014,.15).rotation.y = side*.29

func _timber(root: Node3D, bed: Node3D, run: float, w: float, h: float, l: float) -> void:
	# Piles of Euro pallets under reclaimed scaffold planks.
	for stack in 4:
		var z := l*.5-.64-stack*1.22
		var layers := floori((h*(.5+(z-.43)/l)-.12)/.184)
		for level in layers:
			var y := level*.184
			var wood: int = [0xae794c,0xc79555,0xd5ad75][(level+stack)%3]
			for offset in [-.48,0,.48]:
				_box(root,wood,0,y+.021,z+offset,w-.13,.042,.17)
				_box(root,wood,0,y+.161,z+offset,w-.13,.046,.2)
			for side in [-1,0,1]:
				_box(root,0x95623a,side*(w*.5-.19),y+.09,z,.19,.096,1.10)
		for side in [-1,1]:
			_box(root,0x73432a,side*.94,layers*.184+.046,z,.13,.092,.89)
	for i in 8:
		_box(bed,[0xc69458,0xb47c42,0xd9ad71][i%3],(i-3.5)*w/8.0,-.041,0,w/8.0-.019,.082,run)
	for z in [-run*.48,-run*.23,run*.06,run*.31,run*.48]:
		_box(bed,IRON,0,.007,z,w,.015,.08)
		for x in [-1,0,1]:
			_box(bed,ZINC,x*w*.4,.018,z,.044,.008,.044)
	for side in [-1,1]:
		_box(bed,0x704024,side*.88,-.115,.86,.14,.15,run-1.72)
		_box(bed,AMBER,side*(w*.5-.05),.022,0,.095,.044,run)

func _loader(root: Node3D, bed: Node3D, run: float, w: float) -> void:
	# Twin perforated tracks, amber side markers and a folding steel tail.
	const BLUE := 0x215173
	_box(root,IRON,0,.43,1.5,1.96,.14,4.35)
	_box(bed,BLUE,0,-.058,0,w,.116,run)
	for side in [-1,1]:
		_wheel(root,side,1.18,1.55,.342,ZINC)
		_wheel(root,side,1.18,2.38,.342,ZINC)
		_box(root,BLUE,side*1.19,.751,1.98,.42,.092,1.72)
		_box(bed,ZINC,side*.84,.013,0,.86,.026,run)
		for i in 23:
			var z := (i-11)*run/23
			for dx in [-.19,.19]:
				_box(bed,IRON,side*.84+dx,.031,z,.245,.012,.095)
		var x: float = side*(w*.5-.05)
		_box(bed,BLUE,x,.054,0,.10,.11,run)
		for i in 7:
			_box(bed,AMBER,x+side*.053,.01,run*(i-3)*.153,.014,.078,.15)
		for i in 8:
			_box(bed,WHITE if i%2 else RED,x,.116,-run*.5+.086+i*.163,.109,.016,.162)
		_box(root,IRON,side*.93,.53,3.54,.12,1.06,.14)
		_box(root,IRON,side*.93,.032,3.54,.29,.064,.34)
	for i in 5:
		_box(bed,ZINC,0,.009,-run*.48+i*.19,.73,.02,.055)

func _earth(root: Node3D, bed: Node3D, run: float, w: float, h: float, l: float) -> void:
	# Compacted earth between two timber retaining cheeks. Boards along
	# the tyre marks make the lip readable from the road.
	for i in 12:
		var step := l/12
		var y := (i+.35)*h/12
		_box(root,[0x98603f,0xb78050,0xa57446][i%3],0,y*.5-.141,step*(i+.5)-l*.5,w-.15,y+.258,step+.009)
	_box(bed,0xb78452,0,-.071,0,w,.142,run)
	for side in [-1,1]:
		var x: float = side*(w*.5-.056)
		_box(bed,0x765034,x,-.092,0,.115,.184,run)
		for i in 5:
			var y := h*(i+.73)/5
			_box(root,0x694129,x,y*.5,(i+.71)*l/5-l*.5,.12,y,.12)
		for i in 3:
			_box(bed,[0xc08d50,0xae7542,0xd2a05f][i],side*(.56+.21*i),.012,0,.2,.025,run)
		for i in 9:
			_box(bed,0x835b3a,side*.77,.03,(i-4)*run*.114,.636,.02,.055)
		for i in 10:
			var size := .16+i*.038
			var stone := _box(root,[0x93633b,0xb4804c,0xa57446][i%3],side*1.38,size*.28-.16,(i-4.5)*.686,size*1.35,size*1.7,.79)
			stone.rotation = Vector3(.13*cos(i),.18*sin(i),side*.37)
		for i in 12:
			var rock := _box(bed,[0x996c49,0x93633b,0xc79962][i%3],side*(1.15+.09*sin(i)),.008,(i-5.5)*run/12,.15,.084,.19)
			rock.rotation.y = side*i*.7
			rock.rotation.z = .3

func place(props, design: String, p: Vector2, heading: float, oil_height := 0.0) -> StaticBody3D:
	var w := 3.0
	var l := 7.5
	var h := 1.65
	match design:
		"pales":
			w = 2.64
			l = 6.6
			h = 1.52
		"plataforma":
			l = 8.4
			h = 1.38
		"tierra":
			l = 7.0
			h = 1.78
		"oliva", "almagra":
			if oil_height > 0.0:
				h = oil_height
		_:
			return props._trailer(p,heading)
	var body: StaticBody3D = props._wedge(w,l,h)
	var key := design + str(h)
	if not _meshes.has(key):
		var root := Node3D.new()
		var bed := Node3D.new()
		root.add_child(bed)
		bed.position.y = h*.5
		bed.rotation.x = -atan2(h,l)
		var run := Vector2(l,h).length()
		match design:
			"pales": _timber(root,bed,run,w,h,l)
			"plataforma": _loader(root,bed,run,w)
			"tierra": _earth(root,bed,run,w,h,l)
			_: _farm(root,bed,run,h,0x467543 if design=="oliva" else 0xa43c25)
		Parts.merge_under(root)
		_meshes[key] = (root.get_node("merged") as MeshInstance3D).mesh
		root.free()
	var view := MeshInstance3D.new()
	view.mesh = _meshes[key]
	body.add_child(view)
	props._place_wedge(body,p,heading,w,l,h)
	props.ramps.back()["design"] = design
	return body

# Surveyed sites, including two perpendicular approaches. The tilted trailer
# stays first for driving practice. The skips and shortcuts are owned elsewhere.
const SITES := [
	["remolque", Vector2(240.015, -1483.065), -0.1654433], # Constitución · frente al aparcamiento
	["tierra", Vector2(-899.946, -1811.670), 1.7513717], # Turleque · salto desde la parcela hacia el otro lado
	["tierra", Vector2(1225.675, 428.954), 0.7717488], # Camino del este · entrada en diagonal al asfalto
	["oliva", Vector2(766.326, -1740.556), -0.7438154], # Viñas al norte
	["pales", Vector2(270.467, -978.139), 2.6424342], # Martín Descalzo · tapia del solar
	["almagra", Vector2(325.003, 1621.352), 1.0958287], # Camino del sur
	["pales", Vector2(509.263, 598.191), 2.7880751], # San Agustín · pasada la curva
	["plataforma", Vector2(338.772, -1826.637), -1.4801358], # Naves del norte
	["tierra", Vector2(518.983, 1771.926), 2.8653550], # Olivos del sur · salto hacia el campo
	["oliva", Vector2(-345.756, 973.608), -2.4626075], # Acceso suroeste
]

func place_town(props) -> void:
	var stops: Array = props.coach_stops()
	for site in SITES:
		var p: Vector2 = site[1]
		var yaw: float = site[2]
		if stops.any(func(stop): return p.distance_to(stop) < props.RAMP_OFF_STOP):
			continue
		# Initial parking precedes Props. A scripted vehicle has priority.
		if props.game.cars.any(func(car): return props.game._near_jump(car.p,p,yaw)):
			continue
		place(props,site[0],p,yaw)

# Two vented olive bins on pallet feet. A single breakable stack with
# the same footprint and mass as the old recycling container.
func harvest_bin(body: Node3D, variant: int) -> void:
	var key := "cosecha" + str(variant % 2)
	if not _meshes.has(key):
		var root := Node3D.new()
		for i in 2:
			var base := i*.71
			var green: int = 0x375c3e if (variant+i)%2 else 0x788839
			for side in [-1,0,1]:
				_box(root,green,side*.59,base+.061,0,.18,.122,.94)
			_box(root,green,0,base+.399,0,1.39,.566,.97)
			for side in [-1,1]:
				for y in [.255,.365,.475,.585]:
					_box(root,0x243825,side*.696,base+y,0,.012,.049,.79)
					_box(root,0x243825,0,base+y,side*.485,1.32,.049,.013)
				for k in 6:
					_box(root,green,side*.70,base+.39,(k-2.5)*.167,.04,.55,.051)
				for k in 9:
					_box(root,green,(k-4)*.16,base+.39,side*.488,.051,.55,.04)
				_box(root,WHITE,0,base+.43,side*.52,.31,.217,.015)
				_box(root,0x496337,.025,base+.474,side*.534,.15,.057,.024).rotation.z = .38
				_box(root,0x372535,-.046,base+.408,side*.536,.093,.091,.022).rotation.z = -.46
			_box(root,green,0,base+.677,0,1.49,.066,1.04)
		_box(root,0x373628,0,1.415,0,1.32,.02,.89)
		for k in 48:
			var olive := _box(root,[0x26202e,0x777b32,0x50521b,0x352433,0x424724][k%5],(k%8-3.5)*.16,1.424+.019*sin(k),(.5+floorf(k/8.0)-3)*.14,.152,.093,.14)
			olive.rotation = Vector3(sin(k),k*.86,.31)
		Parts.merge_under(root)
		_meshes[key] = (root.get_node("merged") as MeshInstance3D).mesh
		root.free()
	var view := MeshInstance3D.new()
	view.mesh = _meshes[key]
	body.add_child(view)
