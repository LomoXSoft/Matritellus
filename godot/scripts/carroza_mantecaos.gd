extends "res://scripts/carroza_desfile.gd"
## Horno de cartón sobre un remolque. La boca mira hacia atrás y la ese suelta a la acera.
const RED := 0xb72837
const RUBY := 0x7d2630
const WHITE := 0xfff3d9
const TEAL := 0x175b55
const BROWN := 0x612f23
const GOLD := 0xffbd48
const FIRE := 0xff7a19
const SUGAR := 0xfff7e5
const METAL := 0x78838b
const CRUST := 0xc47632
const Murmur = preload("res://scripts/murmullo.gd")
const PERIOD := 23.0
var bakers := []
var trays := []
var roller := Node3D.new()
var batch := Node3D.new()
var fire := StandardMaterial3D.new()
var puffs := []
var loose := Node3D.new()
var mother
var tape := Node3D.new()
var request := Murmur.new()
var song := preload("res://scripts/altavoz_cabalgata.gd").new()
var engine := AudioStreamPlayer3D.new()
var generator := AudioStreamPlayer3D.new()
var spoken := -1

func build(parade) -> void:
	chassis(0xb72d20,TEAL,"beret",0)
	fire.albedo_color = Parts.col(FIRE)
	fire.emission_enabled = true
	fire.emission = Color("ff630b")
	_mats[FIRE] = fire
	_cloth()
	_oven()
	_signs()
	_crew(parade)
	song.install(trailer,preload("res://assets/navidad/desfile_mantecaos.ogg"),1.54)
	engine.stream = Sfx.sample("motor_tractor",true)
	engine.unit_size = 6.0
	engine.max_distance = 31
	engine.volume_db = -15
	tractor.add_child(engine)
	engine.position.y = 1.05
	generator.stream = Sfx.sample("motor_maquinaria",true)
	generator.pitch_scale = 1.24
	generator.volume_db = -23
	generator.unit_size = 3.2
	generator.max_distance = 15
	trailer.add_child(generator)
	generator.position.y = 0.8

func _cloth() -> void:
	box(-1.25,0.68,-2,2.5,0.37,4.4,RUBY)
	box(-1.275,0.987,-2.015,2.55,0.1,4.43,WHITE)
	# Mantel de cuadros, con el bajo recogido encima de las ruedas.
	for side in 4:
		var long_side := side%2==1
		var cols := 22 if long_side else 12
		var width := 4.4 if long_side else 2.5
		var radius := 1.25 if long_side else 2.2
		_xf = Transform3D(Basis(Vector3.UP,side*PI/2),Vector3(0,0,0.2))
		for j in cols:
			var x := width*((j+0.5)/cols-0.5)
			var rows := 2 if long_side and absf(x)<0.73 else 3
			for i in rows:
				var col: int = [WHITE,0xe98177,RED][j%2+i%2]
				cbox(Vector3(x,0.91-i*0.19,radius),Vector3(width/cols+0.001,0.191,0.026),col)
			ball(Vector3(x,1.04,radius+0.038),0.042,LAMPS,1.0,7,5)
	_xf = Transform3D.IDENTITY
	_commit_merged(trailer)

func _oven() -> void:
	# La cúpula y los bordes de cartón recortado.
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	var profile := PackedVector2Array([Vector2(-1.04,1.08),Vector2(1.04,1.08)])
	for i in 17:
		profile.append(Vector2(1.04*cos(i*PI/16),1.98+1.04*sin(i*PI/16)))
	slab(profile,1.1,2.15,0xe9b579)
	_xf = Transform3D.IDENTITY
	slab(profile,1.05,0,0xd19356)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	arched(0,1.36,1.91,0.728,1.111,0x431e20)
	arched(0,1.37,1.83,0.65,1.12,0x8e3422)
	for j in 13:
		var a := PI*j/13+0.011
		var b := PI*(j+1)/13-0.011
		var o := Vector3(0,1.91,1.159)
		var u := Vector3(cos(a),sin(a),0)
		var v := Vector3(cos(b),sin(b),0)
		var r := 1.02 if j==6 else 0.952
		quad(o+u*0.718,o+u*r,o+v*r,o+v*0.718,[0xbe4831,0x9f3928,0xd45f36][j%3],Vector3.BACK)
		ball(o+(u+v)*0.419,0.041,LAMPS)
	for side in [-1,1]:
		for j in 3:
			cbox(Vector3(0.836*side,1.45+j*0.182,1.128),Vector3(0.238,0.162,0.07),0xb5482c)
	for j in 13:
		var x := (j-6)*0.092
		var h := 0.18+0.34*(1.0-absf(x))+sin(j*7.95)*0.132
		drum(Vector3(x,1.68,1.146),0.094,0.003,h,FIRE,7)
		drum(Vector3(x+0.018,1.68,1.2),0.071,0.002,h*0.71,LAMPS,7)
	cbox(Vector3(0,1.38,1.24),Vector3(2.08,0.118,0.39),BROWN)
	for j in 9:
		var p := Vector3((j%5-2)*0.331+(0.16 if j>4 else 0.0),1.174+floorf(j/5.0)*0.171,1.169)
		ball(p,0.13,BROWN,0.76)
		ball(p+Vector3.BACK*0.087,0.096,0xdf994e,0.78)
	_xf = Transform3D.IDENTITY
	# Chimenea de ladrillo, remates blancos y ramita de acebo.
	for j in 5:
		cbox(Vector3(0,2.92+0.145*j,0.37),Vector3(0.58,0.143,0.59),0xa63d27 if j%2==0 else 0xc65731)
		cbox(Vector3(0,2.987+0.145*j,0.37),Vector3(0.584,0.015,0.594),0xf1b481)
	cbox(Vector3(0,3.64,0.37),Vector3(0.747,0.16,0.73),WHITE)
	cbox(Vector3(0,3.72,0.37),Vector3(0.548,0.018,0.525),BROWN)
	for side in [-1,1]:
		for j in 3:
			var v := Vector3(side*(0.14+j*0.075),0.17-j*0.062,0)
			bar(Vector3(0,2.879,-1.168),Vector3(0,2.879,-1.168)+v,0.133,0.08,TEAL)
		for j in 7:
			var a := (j+0.5)*PI/7
			ball(Vector3(side*0.996,2.08+0.24*sin(a),-1.04+j*0.34),0.075,WHITE)
	for j in 3:
		ball(Vector3((j-1)*0.114,2.882-0.073*(j%2),-1.208),0.087,RED)
	_commit_merged(trailer)
	# Algodón de la chimenea. La bandeja se desliza sobre la repisa.
	for i in 4:
		var puff := Parts.part("ball",0xfff0d9,Vector3.ZERO,Vector3.ONE)
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		trailer.add_child(puff)
		puffs.append(puff)
	trailer.add_child(batch)
	_tray(batch,1.31,0.77,3,2)
	for side in [-1,1]:
		cbox(Vector3(1.032*side,1.295,-0.009),Vector3(0.11,0.39,2.23),RED)
		for j in 11:
			ball(Vector3(1.104*side,1.278,-1.0+j*0.2),0.049,LAMPS)
	_commit_merged(trailer)

func _tray(parent: Node3D,width: float,depth: float,nx: int,nz: int) -> void:
	cbox(Vector3.ZERO,Vector3(width,0.075,depth),METAL)
	for side in [-1,1]:
		cbox(Vector3(0,0.036,side*depth*0.5),Vector3(width,0.074,0.038),0xd0d5d3)
		cbox(Vector3(side*width*0.5,0.036,0),Vector3(0.038,0.074,depth),0xd0d5d3)
	var r := minf(width/nx,depth/nz)*0.443
	for j in nz:
		for i in nx:
			var p := Vector3(width*((i+0.5)/nx-0.5),0.043,depth*((j+0.5)/nz-0.5))
			drum(p,r*0.89,r,r*0.64,CRUST,10)
			drum(p+Vector3.UP*r*0.64,r,0.85*r,0.21*r,0xe6a45e,10)
			drum(p+Vector3.UP*r*0.845,r*0.87,r*0.77,0.097*r,SUGAR,10)
			# Almendra tostada sobre el azúcar glas.
			var u := Vector3(0.72,0.0,0.48 if (i+j)%2==0 else -0.48)*r
			var almond := p+Vector3.UP*r
			bar(almond-u*0.4,almond+u*0.4,r*0.315,r*0.128,0xa85429)
	_commit_merged(parent)

func _label(parent: Node3D,word: String,at: Vector3,size: float,ink: int) -> Label3D:
	var title := Label3D.new()
	title.text = word
	title.font = preload("res://scripts/menu.gd").paint_font()
	title.font_size = 108
	title.pixel_size = size/108
	title.outline_size = 0
	title.position = at
	title.modulate = Parts.col(ink)
	title.visibility_range_end = 48
	parent.add_child(title)
	return title

func _signs() -> void:
	for side in [-1,1]:
		var sign := Node3D.new()
		trailer.add_child(sign)
		sign.rotation.y = side*PI/2
		sign.position = Vector3(side*1.065,2.006,0.018)
		cbox(Vector3.ZERO,Vector3(2.42,0.945,0.104),RUBY)
		cbox(Vector3.BACK*0.059,Vector3(2.35,0.866,0.047),WHITE)
		cbox(Vector3(0,0.214,0.09),Vector3(2.3,0.361,0.03),TEAL)
		_label(sign,"Fábrica de",Vector3(0,0.224,0.118),0.307,WHITE)
		for edge in [-1,1]:
			for i in 3:
				ball(Vector3((0.82+i*0.119)*edge,0.218,0.131),0.038,LAMPS)
		_commit_merged(sign)
		var text := _label(sign,"MANTECAO",Vector3(-0.138,-0.158,0.114),0.315,RED)
		var span := text.font.get_string_size(text.text,HORIZONTAL_ALIGNMENT_LEFT,-1,text.font_size).x*text.pixel_size
		text.pixel_size *= 1.91/span
		var end := loose if side<0 else Node3D.new()
		sign.add_child(end)
		end.position = Vector3(0.932,0.014,0.134)
		_label(end,"S",Vector3(0,-0.172,0),108*text.pixel_size,RED)
		cbox(Vector3(0,0.001,0.01),Vector3(0.13,0.049,0.015),0xdac99a)
		_commit_merged(end)

func _uniform(n) -> void:
	# La cofia sube por encima del pelo. El delantal va por delante del abrigo.
	drum(Vector3.UP*1.592,0.499,0.444,0.325,WHITE)
	for i in 6:
		var a := i*TAU/6
		ball(Vector3(sin(a)*0.314,1.959,cos(a)*0.314),0.254,SUGAR,0.96)
	ball(Vector3.UP*2.038,0.31,SUGAR,0.87)
	drum(Vector3.UP*1.611,0.501,0.493,0.055,RED)
	_commit_merged(n.neck)
	drum(Vector3.UP*0.878,0.383,0.354,0.124,RED)
	drum(Vector3.UP*0.563,0.393,0.375,0.065,WHITE)
	for j in 10:
		var a := (j-5)*0.179
		var b := a+0.179
		var x := Vector3(sin(a),0,cos(a))
		var y := Vector3(sin(b),0,cos(b))
		quad(x*0.466+Vector3.UP*0.316,y*0.466+Vector3.UP*0.316,y*0.364+Vector3.UP*0.864,x*0.364+Vector3.UP*0.864,WHITE,x)
	cbox(Vector3(0,0.494,0.428),Vector3(0.35,0.165,0.031),0xe6c9a9)
	cbox(Vector3(0,0.57,0.451),Vector3(0.353,0.046,0.025),RED)
	for j in 7:
		var a := 1.22*sin(j*27.3)
		var y := 0.417+j*0.051
		var r := 0.478-(y-0.31)*0.185
		ball(Vector3(sin(a)*r,y,cos(a)*r),0.033,SUGAR,1.31,7,4)
	_commit_merged(n.inner)

func _crew(parade) -> void:
	for i in 6:
		var n = parade._actor([0,5,7,13,16,15][i],[TEAL,TEAL,RED,RED,0x405e83,0x405e83][i],[0.93,0.95,0.77,0.83,0.92,0.88][i],"")
		n.reparent(self,false)
		_uniform(n)
		bakers.append(n)
		if i<2: continue
		var pan := Node3D.new()
		n.inner.add_child(pan)
		_tray(pan,1.04,0.665,3 if i<4 else 2,2 if i<4 else 1)
		trays.append(pan)
	add_child(roller)
	_xf = Transform3D(Basis(Vector3.BACK,-PI/2),Vector3.ZERO)
	drum(Vector3.DOWN*1.39,0.091,0.091,2.78,BROWN)
	drum(Vector3.DOWN*0.81,0.232,0.232,1.62,0xe7a652,20)
	for side in [-1,1]:
		drum(Vector3.UP*(0.756*side-0.037),0.241,0.241,0.074,0xb65a2e)
		ball(Vector3.UP*side*1.34,0.112,BROWN)
	_xf = Transform3D.IDENTITY
	_commit_merged(roller)
	mother = parade._actor(22,RED,0.935,"")
	mother.reparent(trailer,false)
	mother.position = Vector3(-0.664,1.088,1.665)
	mother.rotation.y = -PI/2
	_uniform(mother)
	mother.inner.add_child(tape)
	var roll := Parts.part("ring",GOLD,Vector3.ZERO,Vector3.ONE*0.175)
	roll.rotation.x = PI/2
	tape.add_child(roll)
	add_child(request)
	request.width = 640
	request.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	request.hide()

func _march(route,s: float,seconds: float,dt: float,waiting: bool,gesture: float) -> void:
	for row in 3:
		var at := s+12.3-row*3.47
		var p: Vector2 = route.point(at)
		var f: Vector2 = route.forward(at)
		var yaw := atan2(f.x,f.y)
		var swing := sin(4.0*seconds-row*0.6)
		var lift := smoothstep(-0.6,1.0,swing)*gesture
		if row==0:
			roller.position = Vector3(p.x,MapData.foot(p)+0.91+0.07*swing+1.53*lift,p.y)+Vector3(f.x,0,f.y)*0.71
			roller.rotation = Vector3(seconds*2,yaw,0.053*swing)
		for j in 2:
			var side := 1 if j==0 else -1
			var n = bakers[row*2+j]
			var spot := p+f.orthogonal()*side*(1.07 if row==0 else 0.93)
			n.position = Vector3(spot.x,MapData.foot(spot),spot.y)
			n.rotation.y = yaw if row==0 else yaw+side*(0.32+0.29*swing+0.48*lift)
			n.anim(not waiting,dt,3.8)
			if row==0:
				var handle: Vector3 = n.inner.to_local(roller.to_global(Vector3(side*1.082,0,0)))
				n.box_hands(handle-Vector3.RIGHT*0.186,handle+Vector3.RIGHT*0.186)
			else:
				var pan = trays[(row-1)*2+j]
				pan.position = Vector3(0,0.824+0.069*swing+0.248*lift,0.81)
				pan.rotation.x = 0.13+0.058*swing+0.125*lift
				n.box_hands(pan.position-Vector3(0.546,0,0.06),pan.position+Vector3(0.546,0,-0.06))
				n.neck.rotation.y = side*0.32*cos(seconds+row)

func _repair(t: float,dt: float,audible: bool) -> void:
	# La letra gira sobre la única tira de celo que le queda.
	var drop := smoothstep(2.2,2.64,t)
	var fix := smoothstep(4.65,5.08,t)
	var reach := smoothstep(3.96,4.64,t)*(1.0-smoothstep(5.41,6.17,t))
	loose.rotation.z = drop*(1.0-fix)*(0.94+0.16*sin((t-2.6)*11.0)*exp(-maxf(t-2.6,0)*2))
	mother.idle_tick(dt)
	mother.neck.rotation.y = -reach*0.95+0.28*sin(t*1.6)
	var tip: Vector3 = mother.inner.to_local(loose.to_global(Vector3(0,-0.17,0.03)))
	mother.box_hands(Vector3(-0.46,0.775,0.232).lerp(tip,reach),Vector3(0.51,0.79+0.26*reach,0.29))
	tape.position = mother._hl.position+Vector3(0,0.129,0.051)
	request.visible = audible and t>=2.6 and t<5.13
	if request.visible:
		request.text = Loc.t("na_tape")
		var camera := get_viewport().get_camera_3d()
		if camera and camera.global_position.distance_squared_to(mother.global_position)<18*18:
			var frame := get_viewport().get_visible_rect().size
			var anchor: Vector3 = mother.global_position+Vector3.UP*2.23
			request.follow(camera,anchor,Rect2(frame*Vector2(0.04,0.19),frame*Vector2(0.92,0.69)),26.0)
		else: request.hide()
		var syllable := floori((t-2.6)*7)
		if dt>0 and syllable!=spoken and syllable<11:
			Sfx.voice("aeoeaeoaeae"[syllable],"adult_f",1.08)
		spoken = syllable
	else: spoken = -1

func quiet() -> void:
	song.stop()
	engine.stop()
	generator.stop()
	request.hide()
	spoken = -1

func perform(route,s: float,seconds: float,night: float,dt: float,waiting: bool,gesture: float,gap: float,can_speak: bool) -> void:
	place(route,s,night)
	_march(route,s,seconds,dt,waiting,gesture)
	_repair(fposmod(seconds,PERIOD),dt,can_speak and gap<14.0)
	var out := smoothstep(-0.68,0.67,sin(seconds*1.52))
	batch.position = Vector3(0,1.464,-0.87-0.694*out)
	fire.emission_energy_multiplier = 1.33+0.38*sin(7.7*seconds)+0.22*sin(seconds*11.4)
	for i in puffs.size():
		var u := fposmod(seconds*0.51+i*0.25,1.0)
		puffs[i].position = Vector3(sin(u*6+i)*u*0.145,3.75+0.85*u,0.37-0.91*u*u)
		puffs[i].scale = Vector3.ONE*(0.014+0.182*sin(u*PI))
	if gap<33.0 and dt>0:
		if not engine.playing: engine.play()
		engine.pitch_scale = 0.72 if waiting else 0.93+0.022*sin(seconds*2.61)
	else: engine.stop()
	if gap<22.0 and dt>0:
		if not generator.playing: generator.play()
	else: generator.stop()
