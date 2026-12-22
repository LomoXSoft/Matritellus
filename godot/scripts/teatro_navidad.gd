extends "res://scripts/tapizado.gd"
## Sala con la boca del escenario en Z=0 y el pasillo hacia +Z.
const Spectator = preload("res://scripts/npc.gd")
const Ensemble = preload("res://scripts/musicos_navidad.gd")
const Seats = preload("res://scripts/centro_dia_sala.gd")
const ASIDE := 5.0
const INDOORS := 1 << 10
const VELVET := 0xb71650
const STONE_CC := 0xf3e7d4
const OAK := 0x96623e
const DARK := 0x24212a
const WALL_CC := 0xb7b2a7
var music
var lens := Camera3D.new()
var guests := []
var public_figures := []
var lap := []
var lights := []
var fill := OmniLight3D.new()
var bulbs_cc := StandardMaterial3D.new()

func build(game,piece: String,roster: Array) -> void:
	bulbs_cc.albedo_color = Color("fff7cc")
	bulbs_cc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mats["lamp_cc"] = bulbs_cc
	_room()
	_stage()
	_commit()
	_audience(game,roster)
	music = Ensemble.new()
	add_child(music)
	music.position = Vector3(0,1.18,-1.7)
	music.build(piece)
	# Como en el Centro de Día, ni el sol ni el rebote de la calle entran en la sala.
	for mesh in find_children("*","GeometryInstance3D",true,false):
		mesh.layers = INDOORS
		if mesh.material_override==bulbs_cc:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		# Desde el anfiteatro se perdían ojos y cejas con el detalle automático.
		# Sólo estas piezas de la actuación quedan a la vista hasta el fondo de la sala.
		if music.is_ancestor_of(mesh) and mesh.has_meta("far0"):
			mesh.remove_meta("far0")
			mesh.visibility_range_end = 0.0
			mesh.visibility_range_end_margin = 0.0
	lens.near = game.cam.near
	lens.environment = Environment.new()
	lens.environment.background_mode = Environment.BG_COLOR
	lens.environment.background_color = Color("211823")
	lens.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_color = Color("ece5fb")
	lens.environment.ambient_light_energy = 0.46
	lens.far = 60
	add_child(lens)
	lens.make_current()
	game.outline.reparent(lens,false)
	# Luz reflejada del escenario en el primer plano del patio.
	fill.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	fill.light_cull_mask = INDOORS
	fill.light_color = Color("ffe6c9")
	fill.omni_range = 4.25
	fill.light_energy = 0.79
	add_child(fill)

func _glide(a: Vector3,b: Vector3,subject: Vector3,fov: float,t: float) -> void:
	var k := smoothstep(0.0,1.0,t)
	var old := lens.position
	lens.position = a.lerp(b,k)
	lens.look_at(to_global(subject))
	lens.fov = fov-1.6*k
	# En un corte, la interpolación física cruzaría las butacas durante un fotograma.
	if old.distance_squared_to(lens.position)>0.64: lens.reset_physics_interpolation()

# Los cortes los marca la música. La cámara sólo se desplaza dentro de cada plano.
func film(t: float,listener: int,clapping: float) -> bool:
	var duration: float = music.length_s
	var side := 1.0 if listener%2==0 else -1.0
	var aside := clapping<0 and t>=duration*0.42 and t<duration*0.42+ASIDE
	fill.visible = aside
	if clapping>=0:
		_glide(Vector3(-1.04,2.69,1.35),Vector3(1.04,2.96,1.35),Vector3(0,1.58,12.5),54,clapping/4.0)
	elif t<duration*0.23:
		_glide(Vector3(-0.74*side,2.97,12.4),Vector3(0,2.64,9.85),Vector3(0,2.91,-1.4),44,(t+2)/(duration*0.23+2))
	elif t<duration*0.42:
		_detail(-side,(t/duration-0.23)/0.19)
	elif aside:
		var p: Vector3 = guests[listener].position
		var inward := -signf(p.x)
		fill.position = p+Vector3(inward*0.94,1.9,-1.92)
		_glide(p+Vector3(inward*1.12,1.77,-2.79),p+Vector3(inward*0.68,1.68,-2.54),
			p+Vector3(inward*0.06,1.49,-0.10),40,(t-duration*0.42)/ASIDE)
		return true
	elif t<duration*0.81:
		_detail(side,inverse_lerp(duration*0.42+ASIDE,duration*0.81,t))
	else:
		_glide(Vector3(0,8.84,20.35),Vector3(0,8.23,18.47),Vector3(0,3.54,-1.8),37,(t/duration-0.81)/0.19)
	return false

func _detail(side: float,t: float) -> void:
	var solo: bool = music.key=="patio"
	var x := (-1.9 if side<0 else 1.75) if solo else side*2.83
	_glide(Vector3(x+side*1.15,2.49,2.87),Vector3(x-side*0.62,2.96,2.21),
		Vector3(x,2.15,-1.7 if solo else -2.31),34 if solo else 38,t)

func _light(p: Vector3,col: Color,r: float,power: float,house := false) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_cull_mask = INDOORS
	lamp.light_color = col
	lamp.omni_range = r
	lamp.light_energy = power
	lamp.position = p
	add_child(lamp)
	if house: lights.append(lamp)

func dim(k: float) -> void:
	for lamp in lights: lamp.light_energy = lerpf(1.05,0.36,k)
	lens.environment.ambient_light_energy = lerpf(0.59,0.31,k)
	bulbs_cc.albedo_color = Color("fff7cc").lerp(Color("ac886e"),k)

func _room() -> void:
	box(-10.6,-0.22,-9,21.2,0.22,32,0xc3ac91)
	box(-0.88,0.012,1.52,1.76,0.02,21.3,0x535360)
	box(-10.5,0,22.72,21,11.3,0.28,WALL_CC)
	box(-10.6,11.3,-9,21.2,0.32,32,STONE_CC)
	for side in [-1,1]:
		var x: float = 10.36*side
		cbox(Vector3(x,5.65,7),Vector3(0.32,11.3,32),WALL_CC)
		cbox(Vector3(x-side*0.19,0.72,11.94),Vector3(0.06,1.44,21.64),OAK)
		for j in 8:
			var z := 2.45+j*2.52
			cbox(Vector3(10.03*side,6.1,z),Vector3(0.24,7.1,1.48),0x6d5951)
			if j%2==0:
				cbox(Vector3(9.86*side,3.8,z),Vector3(0.12,0.24,0.42),"lamp_cc")
				_light(Vector3(9.27*side,3.82,z),Color("ffd79f"),4.3,0.74)
		for j in 2:
			var x0: float = side*(0.95+j*6.37)
			cbox(Vector3(x0,0.71,22.62),Vector3(6.34,1.42,0.08),OAK)
	for x in [-8.52,0,8.52]:
		for y in [0,6.27]:
			cbox(Vector3(x,y+1.55,22.49),Vector3(2.63,3.1,0.18),0x4c3127)
			for a in 4:
				for b in 7:
					cbox(Vector3(x+(a-1.5)*0.592,y+0.244+b*0.422,22.36),Vector3(0.55,0.38,0.13),OAK)
			cbox(Vector3(x,y+3.41,22.42),Vector3(0.64,0.21,0.065),0x166341)
			_text("SALIDA",Vector3(x,y+3.41,22.37),27,0xffffff).rotation.y = PI
	for x in [-6,-2,2,6]:
		cbox(Vector3(x,4.03,22.43),Vector3(0.6,0.54,0.32),DARK)
	for y in [4.67,11.18]:
		for j in 4:
			var z := 20.98-j*2.08 if y<5 else 3.2+j*3.49
			cbox(Vector3(0,y,z),Vector3(20.6,0.185,0.32),STONE_CC)
			for x in [-8,-4,0,4,8]:
				drum(Vector3(x,y-0.09,z+0.61),0.108,0.108,0.12,"lamp_cc")
	for x in [-5.1,5.1]:
		for z in [6,12,19]: _light(Vector3(x,3.74,z),Color("ffeac9"),8,1.2,true)
	box(-10.32,4.65,14.4,20.64,0.48,8.32,STONE_CC)
	box(-10.3,4.99,14.35,20.6,0.72,0.18,0xc3bfb9)
	for j in 13:
		var x: float = (j-6)*1.68
		cbox(Vector3(x,5.96,14.44),Vector3(0.037,0.6,0.04),DARK)
	for h in [5.82,6.21]: cbox(Vector3(0,h,14.44),Vector3(20.46,0.044,0.054),DARK)
	for i in 4:
		box(-10.19,5.1+i*0.34,15.2+i*1.52,20.38,0.34,7.42-i*1.52,0x57484a)

func _stage() -> void:
	box(-10.2,0,-8.7,20.4,10.9,0.3,0x0f1017)
	box(-10.2,0,-8.59,20.4,1.1,9.75,0x6c412e)
	for j in 51:
		box(-10.2+j*0.4,0.04,1.15,0.388,1.03,0.055,0xad7248 if j%3 else 0xc08255)
		box(-10.2+j*0.4,1.1,-8.5,0.394,0.08,9.78,0xc89063 if j%4 else 0xcd9668)
	cbox(Vector3(0,1.134,1.278),Vector3(20.4,0.065,0.058),DARK)
	for side in [-1,1]:
		var x: float = side*6.68
		cbox(Vector3(side*8.46,5.7,-0.25),Vector3(3.67,11.4,0.45),WALL_CC)
		cbox(Vector3(x,5,0.11),Vector3(0.45,7.7,0.45),STONE_CC)
		for i in 5:
			cbox(Vector3(x,8.7+i*0.103,0.17),Vector3(0.49+i*0.114,0.12,0.53+i*0.046),STONE_CC)
		cbox(Vector3(x,1.32,0.11),Vector3(0.58,0.28,0.55),STONE_CC)
		cbox(Vector3(8.43*side,4.76,0.29),Vector3(1.05,1.46,0.64),DARK)
		for y in [4.47,5.05]:
			_xf = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(8.43*side,y,0.62))
			drum(Vector3.ZERO,0.245,0.218,0.055,0x10111a)
			_xf = Transform3D.IDENTITY
		for i in 6:
			cbox(Vector3(8.7*side,0.094+i*0.195,3.63-i*0.401),Vector3(2.1,0.2+i*0.39,0.405),OAK)
		bar(Vector3(side*9.67,1.04,3.65),Vector3(side*9.67,2.18,1.32),0.062,0.07,DARK)
		for j in 7:
			drum(Vector3(side*(5.68+j*0.21),1.18,-0.37),0.15,0.21,7.68,0x611331 if j%2 else 0x3e1427)
		_light(Vector3(side*3.86,3.54,0.17),Color("fff1de"),5.9,0.56)
		_light(Vector3(side*7.9,3.45,1.46),Color("a7c7ff"),5.9,0.42)
	for i in 40:
		drum(Vector3((i-19.5)*0.32,1.16,-7.64),0.23,0.25,8,0x231e2b if i%2 else 0x191521)
		drum(Vector3((i-19.5)*0.32,7.21,-0.25),0.19,0.18,1.94,0x551029 if i%2 else 0x42132a)
		cbox(Vector3((i-19.5)*0.347,9.15,0.37),Vector3(0.143,0.17,0.21),STONE_CC)
	cbox(Vector3(0,10.24,-0.26),Vector3(14.1,2.32,0.5),WALL_CC)
	for i in 3: cbox(Vector3(0,8.98+i*0.159,0.13),Vector3(14.05+i*0.27,0.141,0.56+i*0.14),STONE_CC)
	cbox(Vector3(0,6.8,-1.56),Vector3(12.4,0.09,0.1),DARK)
	for i in range(-4,5):
		drum(Vector3(1.32*i,6.37,-1.56),0.21,0.148,0.47,DARK)
		drum(Vector3(1.32*i,6.34,-1.56),0.169,0.166,0.04,"lamp_cc")
		if abs(i)==3: _light(Vector3(i*1.32,4.7,-3.96),Color("a7c7ff"),6.2,0.74)
	# Un solo foco con sombra para que los pies y los atriles se apoyen en la tarima.
	var key := SpotLight3D.new()
	key.position = Vector3(-1.2,6.12,2.81)
	key.light_color = Color("ffe6c3")
	key.light_energy = 3.2
	key.light_cull_mask = INDOORS
	key.spot_range = 14
	key.spot_angle = 57
	key.shadow_enabled = false
	add_child(key)
	key.look_at(to_global(Vector3(0,1.8,-2.46)))
	for i in 37:
		var p := Vector3((i-18)*0.29,5.71-0.49*absf(sin(i*PI/18)),-7.11)
		ball(p,0.151,0x21533c,1.0,7,5)
		ball(p+Vector3(0,-0.065,0.132),0.071,"lamp_cc" if i%3 else 0xc83838)
	var center := Vector3(0,5.64,-6.8)
	var last := center+Vector3.UP*0.64
	for j in range(1,11):
		var tip := center+Vector3.UP.rotated(Vector3.BACK,TAU*j/10)*(0.64 if j%2==0 else 0.294)
		bar(last,tip,0.062,0.062,0xffcb61)
		last = tip
	_light(Vector3(0,5.45,-6.28),Color("ffb342"),3.2,1.65)

func _audience(game,roster: Array) -> void:
	# La tapicería se construye una vez y se comparte en todas las filas.
	_pad(Vector3(0,0.854,0.34),Vector3(1.024,1.03,0.182),VELVET,-0.09)
	_pad(Vector3(0,0.46,-0.028),Vector3(0.996,0.17,0.76),0xb12059)
	cbox(Vector3(0,0.23,0.08),Vector3(0.41,0.48,0.32),DARK)
	for side in [-1,1]:
		cbox(Vector3(0.525*side,0.42,0.03),Vector3(0.076,0.83,0.194),DARK)
		_pad(Vector3(0.525*side,0.82,0),Vector3(0.118,0.094,0.71),0x393640)
	var sample := Node3D.new()
	_commit_merged(sample)
	for mesh in sample.get_children():
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = mesh.mesh
		many.instance_count = 14*16
		var seats := MultiMeshInstance3D.new()
		seats.multimesh = many
		seats.material_override = mesh.material_override
		add_child(seats)
		for j in 16:
			for i in 14:
				many.set_instance_transform(j*14+i,Transform3D(Basis.IDENTITY,_place(i,j))*mesh.transform)
	sample.free()
	for j in [1,3,5,7,9,10,12,14]:
		for i in 14:
			if (j*7+i*13)%5>2 or (j==14 and i==8) or (j==12 and i in [0,7]): continue
			var id: String = roster[guests.size()] if guests.size()<roster.size() else ""
			var n = game.named.get(id)
			var look: Dictionary = n.look_data if is_instance_valid(n) else Seats.TABLE_LOOKS.get(id,{})
			var named := id!="" and not look.is_empty()
			var figure := _sit(look if named else game.street_look(i+j*14),_place(i,j))
			if named:
				figure.id = id
				guests.append(figure)
	_sit(game.player.look,_place(8,14))

func _place(i: int,j: int) -> Vector3:
	var x: float = (1.51+(i%7)*1.142)*(1 if i>=7 else -1)
	if j>=12: return Vector3(x,5.44+(j-12)*0.34,15.93+(j-12)*1.52)
	return Vector3(x,0,4.14+j*1.45)

func _sit(look: Dictionary,p: Vector3) -> Spectator:
	# La copia sentada conserva sus manos y su murmullo, sin tocar al vecino de la calle.
	var actor := Spectator.new()
	actor.merge_ok = true
	actor.collision_layer = 0
	actor.collision_mask = 0
	var figure: Node3D = actor.sit(look,false)
	actor.add_child(figure)
	actor.position = p+Vector3(0,0.49,-0.12)
	figure.rotation.y = PI
	figure.scale *= 0.835
	add_child(actor)
	public_figures.append(actor)
	lap.append(actor._hl.position.z)
	return actor

func audience(listener: int,line: String,elapsed: float,clapping: float,dt: float) -> void:
	var guest: Spectator = guests[listener]
	if line!="" and not guest.is_barking():
		guest.bark(line,ASIDE)
		# Un plano corto necesita letra más pequeña en el mundo que un paseo por la calle.
		var label := guest._label
		label.layers = INDOORS
		label.position.y = 1.94
		label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		label.width = 680
		label.pixel_size = 0.00252
	elif line=="" and guest.is_barking():
		# La duración sigue a la partitura, incluso si se salta a los aplausos.
		guest.tick_bark(ASIDE)
	for i in public_figures.size():
		var person: Spectator = public_figures[i]
		var turn := 0.03*sin(elapsed+i)
		if person==guest and line!="": turn = 0.33*signf(person.position.x)
		person.vis.rotation.y = lerp_angle(person.vis.rotation.y,PI+turn,1-exp(-6*dt))
		person.vis.rotation.x = 0.024*sin(elapsed*(12 if clapping>=0 else 2.2)+i)
		if clapping>=0: _clap(person,i,clapping)

func lower_hands() -> void:
	for i in public_figures.size(): _clap(public_figures[i],i,0.0)

func _clap(person: Spectator,i: int,t: float) -> void:
	# Cada butaca entra a destiempo y conserva la postura de reposo de su personaje.
	var delay := (i*7%11)*0.024
	var lift := smoothstep(delay,delay+0.29,t)*(1-smoothstep(3.35+delay,3.98,t))
	var beat := maxf(0,t-delay)*PI*(2.45+(i*3%7)*0.14)
	var spread := lerpf(0.20,0.115+0.27*absf(cos(beat)),lift)
	var height := lerpf(0.50,0.96+0.045*sin(beat+i),lift)
	var reach := lerpf(lap[i],maxf(lap[i]+0.12,0.56),lift)
	person.box_hands(Vector3(-spread,height,reach),Vector3(spread,height,reach))
