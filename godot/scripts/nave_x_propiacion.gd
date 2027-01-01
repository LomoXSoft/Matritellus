extends "res://scripts/obra.gd"
const Band = preload("res://scripts/grupo_x_propiacion.gd")
const INDOORS := 1 << 10
const BLACK := 0x18161e
const STEEL := 0x514c56
const RED := 0xc32223
const WHITE := 0xffe6bc
var lens := Camera3D.new()
var band := Band.new()
var guests := []
var gels := []
var washes := []
var cones := []
var shot := -1

func build(game) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_warehouse()
	_rig()
	_commit()
	add_child(band)
	band.build(game.fondo_casa.EDMUNDO_LOOK)
	_floor(game)
	_commit()
	for m in find_children("*","GeometryInstance3D",true,false):
		m.layers = INDOORS
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if m.has_meta("far0"):
			m.remove_meta("far0")
			m.visibility_range_end = 0
			m.visibility_range_end_margin = 0
	lens.environment = Environment.new()
	lens.environment.background_mode = Environment.BG_COLOR
	lens.environment.background_color = Color("1d1018")
	lens.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_color = Color("d4d7ff")
	lens.environment.ambient_light_energy = 0.39
	lens.near = game.cam.near
	lens.far = 36
	add_child(lens)
	lens.make_current()
	game.outline.reparent(lens,false)
	perform(0,-1)

func _poster(x: float,y: float,z: float,w: float,h: float) -> void:
	if not _mats.has("logo"):
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = Parts.texture("res://assets/moda/x_propiacion.png")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color("ffe8cf")
		_mats["logo"] = mat
	quad(Vector3(x-w/2,y+h/2,z),Vector3(x+w/2,y+h/2,z),Vector3(x+w/2,y-h/2,z),Vector3(x-w/2,y-h/2,z),
		"logo",Vector3.BACK,[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])

func _warehouse() -> void:
	box(-7,-0.25,-6,14,0.25,18,0x64565b)
	box(-7,0,-6,14,7.5,0.25,0x643a39)
	box(-7,0,11.4,14,7.5,0.25,0x71423d)
	box(-7,7.3,-6,14,0.2,18,0x2d252e)
	for j in 35:
		box(-6.9,j*0.21,-5.748,13.8,0.012,0.01,0x341e25)
		for i in 23: box(-6.84+i*0.60+0.29*(j%2),j*0.21,-5.746,0.013,0.21,0.009,0x341e25)
	for j in 5:
		var z := -5.5+j*4.09
		box(-6.9,6.65,z,13.8,0.23,0.19,STEEL)
		for s in [-1,1]:
			var x: float = 6.72*s
			box(x,0,z,0.18,7.26,0.18,STEEL)
			bar(Vector3(x,5,z),Vector3(x*0.67,6.85,z),0.11,0.12,STEEL)
	for s in [-1,1]:
		var x: float = 6.95*s
		cbox(Vector3(x,3.7,2.9),Vector3(0.18,7.4,17.9),0x6d4948)
		cbox(Vector3(x*0.985,0.87,2.9),Vector3(0.16,1.74,17.9),0x322c40)
		for j in 8:
			cbox(Vector3(x*0.978,4.45,0.14+j*1.41),Vector3(0.15,1.42,1.35),BLACK)
			cbox(Vector3(x*0.968,4.45,0.14+j*1.41),Vector3(0.04,1.24,1.19),0x282e50)
			cbox(Vector3(x*0.958,4.45,0.14+j*1.41),Vector3(0.045,0.056,1.38),BLACK)
		# Folded metal shutters and the fire exit at the back of the peña.
		cbox(Vector3(s*3.92,1.82,11.21),Vector3(4.79,3.64,0.16),0x433e49)
		for j in 16: cbox(Vector3(s*3.92,j*0.22,11.1),Vector3(4.76,0.04,0.04),0x231e28)
	box(-1.16,0,11,2.32,2.85,0.18,0x254338)
	box(-1.13,1.27,10.94,2.26,0.06,0.1,STEEL)
	box(-0.74,3.03,11,1.48,0.43,0.1,0x237957)
	_text("SALIDA",Vector3(0,3.25,10.98),42,WHITE,0.0062).rotation.y = PI
	# Timber platform on pallets.
	box(-6,0,-5.6,12,0.93,6,0x403439)
	for j in 23: box(-6,0.93,-5.6+j*0.264,12,0.07,0.26,[0x614341,0x58413c,0x634641][j%3])
	for j in 8:
		box(-5.96+j*1.5,0.055,0.41,1.43,0.85,0.1,0x231d24)
		for k in 4: box(-5.96+j*1.5,0.1+k*0.226,0.51,1.43,0.131,0.07,0x89583c)
	box(-1.54,1,-4.71,3.08,0.24,2.52,BLACK)
	for j in 3: box(-1.41+j*1.02,1.07,-2.178,0.76,0.032,0.02,STEEL)
	# Hand painted banner and two black/red flags.
	box(-2.74,2.85,-5.57,5.48,3.57,0.09,0x020203)
	_poster(0,4.74,-5.46,4.66,3.25)
	for s in [-1,1]:
		var x: float = 3.78*s
		for i in 2:
			bar(Vector3(2.74*s,3.23+i*2.99,-5.5),Vector3(5.84*s,3.01+i*3.41,-5.61),0.028,0.028,0xb48c6a)
		cbox(Vector3(x,4.24,-5.33),Vector3(1.33,3.52,0.056),0x0f1018)
		tri(Vector3(x-0.665,6,-5.29),Vector3(x+0.665,6,-5.29),Vector3(x-0.665,2.48,-5.29),RED,Vector3.BACK)
		for j in 2:
			bar(Vector3(x-0.36,3.76+j*1.02,-5.26),Vector3(x+0.36,4.78-j*1.02,-5.26),0.12,0.10,WHITE)
		_stack(5.03*s,-1.23,3)
		_stack(3.21*s,-3.86,2)
		for j in 2:
			_xf = Transform3D(Basis(Vector3.RIGHT,-0.32),Vector3(s*(1.97+1.93*j),1.18,0.101))
			cbox(Vector3.ZERO,Vector3(1.03,0.3,0.47),BLACK)
			for k in 6: box(-0.46,-0.118+k*0.041,0.239,0.92,0.014,0.01,STEEL)
			_xf = Transform3D.IDENTITY
		for j in 3:
			var p := Vector3(s*(5.78-j*0.65),0,1.2+j*0.19)
			_crate(p,RED if j%2 else 0x49705c)
			if not j: _crate(p+Vector3.UP*0.39,RED)
		for j in 2:
			var last := Vector3(3.34*s,1.015,-3.26)
			for k in 28:
				var p := Vector3(s*(3.25-k*0.088+0.22*sin(k*0.6+j*2)),1.015,-3.26+k*0.124+0.16*sin(k*0.48))
				bar(last,p,0.028,0.026,0x18151a)
				last = p
	for j in 9:
		var p := Vector3(-5.45+j*1.31,1.01,-4.92)
		drum(p,0.063,0.055,0.218,0x38503c)
		drum(p+Vector3.UP*0.049,0.064,0.064,0.08,WHITE)
		drum(p+Vector3.UP*0.218,0.054,0.023,0.085,0x38503c)
		drum(p+Vector3.UP*0.29,0.022,0.022,0.065,0x38503c)

func _stack(x: float,z: float,count: int) -> void:
	_xf = Transform3D(Basis(Vector3.UP,-0.16*signf(x)),Vector3(x,1,z))
	for i in count:
		var y := 0.55+i*1.11
		cbox(Vector3(0,y,0),Vector3(1.33,1.08,0.76),0x16141a)
		cbox(Vector3(0,y,0.389),Vector3(1.23,0.96,0.024),0x38313a)
		for j in [-1,1]:
			for k in [-1,1]:
				var p := Vector3(j*0.3,y+k*0.234,0.41)
				var frame := _xf
				_xf = frame*Transform3D(Basis(Vector3.RIGHT,PI/2),p)
				drum(Vector3.ZERO,0.227,0.213,0.04,BLACK,18)
				drum(Vector3.UP*0.04,0.185,0.165,0.025,0x423e45,18)
				ball(Vector3.UP*0.065,0.072,BLACK,0.48)
				_xf = frame
		for j in 7: box(-0.55+j*0.17,y+0.471,0.39,0.12,0.026,0.024,0x867775)
	var h := count*1.11
	box(-0.53,h,-0.27,1.06,0.247,0.54,BLACK)
	box(-0.505,h+0.045,0.27,1.01,0.14,0.03,0xd3984b)
	for i in 7: ball(Vector3(i*0.11-0.32,h+0.115,0.319),0.037,BLACK)
	_text("MUNDO",Vector3(0,h-0.545,0.496),42,WHITE,0.0038).rotation.z = 0.06
	_xf = Transform3D.IDENTITY

func _crate(p: Vector3,col: int) -> void:
	for i in 3:
		for j in 2:
			drum(p+Vector3(i*0.193,0,j*0.156),0.07,0.061,0.37,0x53432a,7)
			drum(p+Vector3(i*0.193,0.37,j*0.156),0.027,0.027,0.083,0x594726,7)
	box(p.x-0.096,p.y,p.z-0.092,0.58,0.27,0.34,col)
	for j in 2: box(p.x-0.11,p.y+0.23+j*0.102,p.z-0.1,0.605,0.048,0.37,col)
	_text("CERVEZA",p+Vector3(0.19,0.14,0.252),32,WHITE,0.0025)

func _light(p: Vector3,c: String,r: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_cull_mask = INDOORS
	lamp.light_color = Color(c)
	lamp.position = p
	lamp.omni_range = r
	add_child(lamp)
	washes.append(lamp)

func _rig() -> void:
	_light(Vector3(-1.7,4.43,1.18),"fff9ea",7.5)
	_light(Vector3(2.92,3.93,0.52),"ffddc3",6.45)
	_light(Vector3(-3.2,3.44,-3.74),"ff2818",5.86)
	_light(Vector3(3.18,3.84,-3.74),"ff5320",5.86)
	_light(Vector3(0,3.78,4.35),"f98669",9)
	for z in [-3.6,-0.7]:
		for i in 2: bar(Vector3(-6,6.12+i*0.41,z),Vector3(6,6.12+i*0.41,z),0.082,0.082,STEEL)
		for i in 24:
			bar(Vector3(-6+i*0.5,6.12+i%2*0.41,z),Vector3(-5.5+i*0.5,6.53-i%2*0.41,z),0.043,0.043,STEEL)
	for i in 3:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(["ff341c","ffb337","fff2c7"][i])
		_mats["gel"+str(i)] = mat
		gels.append(mat)
	for side in [-1,1]:
		for j in 5:
			var p := Vector3(side*(1.25+j*0.97),5.79,-3.60 if j%2 else -0.7)
			drum(p,0.212,0.19,0.35,BLACK)
			ball(p,0.197,"gel"+str(j%3),0.5)
			if j in [0,2,4]: _beam(p,side,j)
		for j in 4:
			var p := Vector3(4.51*side,2.54+j*0.81,-4.98)
			ball(p,0.3,BLACK)
			ball(p+Vector3.BACK*0.15,0.246,"gel"+str(j%2))
	# A chain of bulbs across the back wall for the reverse shots.
	for j in 29:
		var p := Vector3(-6.72+0.48*j,4.9-0.43*absf(sin(j*PI/14)),10.8)
		ball(p,0.084,"gel"+str(j%3),1.28,7,5)
		if j>0: bar(p,Vector3(p.x-0.48,4.9-0.43*absf(sin((j-1)*PI/14)),10.8),0.03,0.03,BLACK)

func _beam(p: Vector3,side: int,j: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		for v in [0,1,2,0,2,3]:
			var theta := (i+int(v in [1,2]))*TAU/12
			var u := 1.0 if v>=2 else 0.0
			st.set_color(Color(1,1,1,0.105*(1.0-u)))
			st.add_vertex(Vector3(sin(theta)*(0.145+u*1.28),-u*5.55,cos(theta)*(0.145+u*1.28)))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = gels[j%3].albedo_color
	var beam := MeshInstance3D.new()
	beam.mesh = st.commit()
	beam.material_override = m
	beam.position = p
	add_child(beam)
	cones.append([beam,side,j])

func _floor(game) -> void:
	var guests_98 := ["maruja","chema","marciano","foski"]
	var rng := RandomNumberGenerator.new()
	rng.seed = 1998
	for row in 4:
		for col in 7:
			var i := guests.size()
			var n := Band.Ch.new()
			var look := {"hair_style":[20,36,39,15,45,14,36,29,5,21,30,44,2][i%13],
				"skin":[0xf9be87,0xe29d72,0xf5c4a0,0xad6d4e][(i+row)%4],"brows":i%3,
				"hair":[0x241d21,0xb12224,0x32201b,0x513129,0x241c1c,0xeda138][i%6],
				"eyes":i%3,"earrings":1 if i%2 else 0,"bottom":1+i%3,
				"shirt":[0x1e1b21,0x782126,0x42422c,0x252838,0x26202e][i%5],
				"top":[71,3,77,0,78,114,1,40,49][i%9],"shoes":BLACK}
			if i in [2,5,7,11]:
				var guest = game.named.get(guests_98[[2,5,7,11].find(i)])
				if is_instance_valid(guest):
					for key in ["skin","eyes","eye_color","nose","glasses","brows","face"]:
						if guest.look_data.has(key): look[key] = guest.look_data[key]
					look.hair = 0x39211c
					look.hair_style = {2:29,5:20,7:15,11:39}[i]
			n.merge_ok = true
			n.setup(look)
			n.collision_layer = 0
			n.collision_mask = 0
			n.position = Vector3((col-3)*1.28+(row%2-0.5)*0.46+rng.randf_range(-0.08,0.08),0,
				1.69+row*1.39+rng.randf_range(-0.12,0.12))
			n.vis.scale = Vector3.ONE*rng.randf_range(0.84,1.01)
			drum(n.position,0.39,0.37,0.008,0x33262b,10)
			n.rotation.y = PI+atan2(n.position.x,n.position.z+2.7)*0.63
			add_child(n)
			guests.append(n)

# Cada fila termina en el siguiente corte de la grabación. La última columna
# es la focal expresada como ángulo vertical. No se interpola entre planos.
const CUTS := [
	[0.0,Vector3(-3.64,2.52,-0.27),Vector3(-2.76,3.8,-1.69),Vector3(-3.15,2.83,-3.18),36],
	[3.87,Vector3(-2.23,1.5,0.88),Vector3(-1.75,1.59,0.79),Vector3(-1.83,1.71,-0.54),32],
	[6.28,Vector3(-0.33,2.21,0.93),Vector3(-0.81,2.24,0.98),Vector3(-1.43,2.29,-0.95),39],
	[9.13,Vector3(-1.38,3.18,7.44),Vector3(0,4.14,6.6),Vector3(0,2.58,-1.52),49],
	[14.97,Vector3(1.7,1.71,0.35),Vector3(2.78,1.62,0.68),Vector3(2.66,1.98,-1.24),47],
	[18.48,Vector3(1.75,3.45,-1.51),Vector3(0.65,3.47,-1.95),Vector3(0.02,2.33,-3.35),49],
	[20.81,Vector3(-2.44,2.14,1.5),Vector3(-1.23,1.91,1.09),Vector3(-1.48,2.02,-0.8),47],
	[25.48,Vector3(2.21,2.43,1.23),Vector3(1.38,1.82,1.04),Vector3(0.58,2.18,-0.59),39],
	[30.16,Vector3(-4.37,2.33,1.13),Vector3(-3.82,2.77,0.56),Vector3(-0.6,2.13,-1),48],
	[34.79,Vector3(-0.34,2.38,-0.11),Vector3(-0.89,2.96,0.1),Vector3(-0.4,1.68,3.9),58],
	[39.43,Vector3(1.94,3.33,6.95),Vector3(-0.99,2.68,5.51),Vector3(0,2.46,-1.84),50],
	[43.99,Vector3(-0.57,2.04,1.52),Vector3(-1.73,2.09,1.21),Vector3(-1.3,1.98,-0.92),52],
	[48.66,Vector3(-1.5,2.85,-1.99),Vector3(-0.85,3.26,-1.43),Vector3(0.06,2.36,-3.52),40],
	[53.29,Vector3(4.5,2.58,0.3),Vector3(3.43,2.12,0.6),Vector3(1.34,2.12,-1),51],
	[57.9,Vector3(-1.25,2.46,4.99),Vector3(-0.36,2.42,3.78),Vector3(0.03,2.66,-1.9),51],
	[62.53,Vector3(0.12,2.44,1.33),Vector3(1.18,2.0,1.4),Vector3(0.59,2.17,-0.69),37],
	[67.12,Vector3(-3.14,1.76,0.05),Vector3(-2.41,1.65,0.51),Vector3(-1.78,1.81,-0.6),35],
	[71.74,Vector3(2.02,2.68,-0.09),Vector3(1.6,2.81,0.14),Vector3(1.39,1.44,2.82),55],
	[76.04,Vector3(-3.84,5.05,5.8),Vector3(0.61,4.08,6.53),Vector3(0.0,2.46,-1.38),52],
	[80.65,Vector3(1.53,2.28,0.07),Vector3(2.08,1.6,0.45),Vector3(2.74,2.06,-1.41),44],
	[85.24,Vector3(-1.07,2.03,2.8),Vector3(-0.27,2.58,2.49),Vector3(-0.55,2.16,-0.76),43],
	[89.85,Vector3(1.19,3.07,-1.4),Vector3(-0.33,3.74,-1.57),Vector3(0,2.37,-3.31),47],
	[94.48,Vector3(-4.22,2.54,0.13),Vector3(3.42,2.29,0.76),Vector3(-0.08,2.1,-1.31),61],
	[103.62,Vector3(1.55,3.57,1.48),Vector3(-0.17,2.5,1.13),Vector3(0.57,2.23,-0.68),40],
	[108.17,Vector3(-0.58,2.25,0.44),Vector3(-1.83,2.31,0.91),Vector3(-1.47,2.19,-0.89),45],
	[112.57,Vector3(-2.44,2.81,-2.36),Vector3(-1.22,3.56,-2.51),Vector3(-0.26,1.81,2.95),56],
	[117.11,Vector3(-0.82,3.37,0.22),Vector3(-1.83,3.22,0.32),Vector3(-0.75,1.48,3.45),65],
	[121.42,Vector3(0.2,2.8,5.53),Vector3(1.91,3.33,6.78),Vector3(-0.15,2.48,-1.46),50],
	[125.99,Vector3(-2.84,1.74,0.99),Vector3(-1.33,1.88,1.21),Vector3(-1.56,2.08,-0.88),43],
	[130.56,Vector3(3.94,2.61,1.57),Vector3(1.78,2.23,1.39),Vector3(0.59,2.16,-0.88),52],
	[135.13,Vector3(-2.54,3.6,-2.16),Vector3(-3.02,3.06,-1.72),Vector3(-0.07,1.39,3.7),59],
	[138.77,Vector3(-1.73,2.21,1.26),Vector3(-0.97,1.95,1.11),Vector3(-1.46,2.23,-0.87),38],
	[142.27,Vector3(-0.32,2.89,5.13),Vector3(0.55,4.37,7.75),Vector3(0.0,2.45,-1.15),52],
]

func _film(t: float) -> void:
	var index := 0
	while index+1<CUTS.size() and t>=CUTS[index+1][0]: index += 1
	var cut: Array = CUTS[index]
	var end: float = CUTS[index+1][0] if index+1<CUTS.size() else 150.7
	var k := smoothstep(cut[0],end,t)
	lens.position = cut[1].lerp(cut[2],k)
	lens.look_at(to_global(cut[3]+Vector3(0.017*sin(t*3.1),0.012*sin(t*4.05),0)))
	lens.fov = cut[4]-1.8*k
	if index!=shot:
		shot = index
		lens.reset_physics_interpolation()

# The song speeds up a little; follow the recording at the section boundaries.
const PULSES := [[0.43,0],[9.135,15],[20.81,35],[39.51,67],[58.10,99],[76.62,131],
	[95.05,163],[113.42,195],[121.415,209],[130.556,225],[138.765,239],[146.835,252]]
func _beat(t: float) -> float:
	var i := 1
	while i<PULSES.size()-1 and t>PULSES[i][0]: i+=1
	var a: Array = PULSES[i-1]
	var b: Array = PULSES[i]
	return TAU*lerpf(a[1],b[1],inverse_lerp(a[0],b[0],t))

func perform(t: float,applause: float) -> void:
	var now := t+maxf(0,applause)
	var beat := _beat(now)
	var chorus := (t>=39.43 and t<57.90) or (t>=76.04 and t<94.48) or t>=121.415
	var chant := smoothstep(112.10,112.68,t)*(1-smoothstep(120.87,121.42,t))
	var energy := (1.0 if chorus else 0.52)*lerpf(0.27,1,smoothstep(8.7,9.26,t))
	if t>138.76 and t<142.24: energy = 0.32
	var clap := smoothstep(-0.35,0.34,applause)
	band.play(t,beat,energy,chant,clap)
	for i in guests.size():
		var n = guests[i]
		var jump := maxf(0,0.5-0.5*cos(beat*(0.5 if i%4==0 else 1.0)+i*0.44)-0.25)
		var pogo := energy*(0.12+0.07*(i%4))*(1.0-clap)
		n.vis.position.y = pogo*jump
		n.vis.position.x = sin(now*3.6+i)*pogo*0.32
		n.vis.rotation.z = 0.09*sin(beat*0.5+i)*energy
		var sway := sin(beat+i*0.52)
		var pitch := Basis(Vector3.RIGHT,-0.16+sway*energy*0.18)
		var pivot := Vector3.UP*1.14
		n.neck.transform = Transform3D(pitch,pivot-pitch*pivot)
		var raised := maxf(chant,(0.5+0.5*sin(now*1.5+i))*energy)
		var hollow := Vector3(0.135+0.18*absf(sway),0.88,0.51)
		var left := Vector3(-0.52,0.65+0.11*sway,0.18).lerp(Vector3(-0.59,1.89+0.17*jump,0.19),raised)
		var right := Vector3(0.51,0.67,0.16).lerp(Vector3(0.62,1.95+0.2*jump,0.16),maxf(chant,raised if i%3==0 else energy-raised))
		n.box_hands(left.lerp(Vector3(-hollow.x,hollow.y,hollow.z),clap),right.lerp(hollow,clap))
		n.set_blink(smoothstep(0.079,0,absf(fmod(now+0.81*i,4.56)-1.12)))
	var hit := (0.5+0.5*cos(beat))*energy
	washes[0].light_energy = 1.08+0.17*hit
	washes[1].light_energy = 1.04+0.20*hit
	washes[2].light_energy = 0.78+1.06*energy+0.33*hit
	washes[3].light_energy = 0.76+1.05*energy+0.31*hit
	washes[4].light_energy = 0.75+0.48*energy+0.78*chant
	for pair in cones:
		pair[0].rotation = Vector3(0.05+0.28*sin(now*0.71+pair[2]),0,-pair[1]*(0.39+0.32*sin(now*0.84+pair[2])))
		pair[0].visible = t>=9.13 and chant<0.7
	_film(now)
