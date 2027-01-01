extends "res://scripts/obra.gd"
## Cuatro músicos independientes de los vecinos presentes en la partida.
const Ch = preload("res://scripts/chara.gd")
const DARK := 0x191820
const METAL := 0xbfc4c6
const IVORY := 0xffefcf
const RED := 0xc42220
const EDDY := Vector3(-1.45,1.0,-0.95)
const VOICE := Vector3(0.57,1.0,-0.64)
const LEAD := Vector3(2.85,1.0,-1.47)
const KIT := Vector3(0.02,1.24,-3.56)
var members := []
var axes := []
var sticks := []
var cymbals := []
var mic: Node3D
var vocal_mic: Node3D

func _musician(at: Vector3,outfit: Dictionary) -> void:
	var actor := Ch.new()
	actor.merge_ok = true
	actor.setup(outfit)
	actor.collision_layer = 0
	actor.collision_mask = 0
	add_child(actor)
	actor.position = at
	members.append(actor)
	drum(at+Vector3.DOWN*0.003,0.42,0.41,0.009,0x211c24)

func build(look: Dictionary) -> void:
	var young := look.duplicate()
	young.merge({"top":Ch.Confeccion.X_PROPIACION,"bottom":1,"shirt":DARK,"shirt2":DARK,
		"hair_style":15,"hair":0x201b21,"face":0,"earrings":1,"pendant":0,"shoes":DARK},true)
	_musician(EDDY,young)
	_musician(LEAD,{"top":71,"shirt":0x242126,"bottom":3,"hair":0xeed080,"hair_style":20,
		"brows":1,"skin":0xba744b,"eyes":1,"earrings":1,"shoes":DARK,"pendant":1})
	_musician(VOICE,{"top":78,"shirt":0x241d24,"shirt2":RED,"bottom":3,"hair":0xb81b23,
		"hair_style":36,"brows":1,"face":3,"skin":0xf5bd92,"eye_color":0x533527,"earrings":1})
	_musician(KIT,{"top":49,"shirt":IVORY,"hair_style":5,"hair":0x36251e,"skin":0xeb9d69,
		"brows":2,"glasses":2,"bottom":2,"eyes":1})
	_commit()
	_strings(members[0],true)
	_strings(members[1],false)
	# Edmundo se arrima al micro al principio; para el último coro lo saca del pie.
	var foot := EDDY+Vector3(0.65,0,0.93)
	drum(foot,0.196,0.183,0.044,DARK)
	drum(foot,0.018,0.018,1.05,METAL)
	bar(foot+Vector3.UP*1.03,EDDY+Vector3(0.20,1.00,0.67),0.032,0.034,DARK)
	_commit()
	mic = _microphone(members[0])
	vocal_mic = _microphone(members[2])
	_drums()

func _microphone(actor) -> Node3D:
	var prop := Node3D.new()
	actor.inner.add_child(prop)
	drum(Vector3(0,-0.185,0),0.025,0.036,0.21,DARK)
	drum(Vector3(0,-0.06,0),0.038,0.038,0.035,0xf5b035)
	ball(Vector3(0,0.067,0),0.068,METAL,1.18)
	drum(Vector3(0,0.057,0),0.069,0.069,0.016,0x646677)
	_commit_merged(prop)
	return prop

func _strings(actor,bass: bool) -> void:
	var prop := Node3D.new()
	actor.inner.add_child(prop)
	axes.append(prop)
	var paint := 0xc0171e if bass else 0xffbe38
	# El origen está en el puente. Mástil, trastes, clavijas y cuerdas reales.
	var outline := PackedVector2Array([Vector2(-0.49,0.15),Vector2(-0.37,0.16),Vector2(-0.23,0.12),
		Vector2(-0.10,0.19),Vector2(0.10,0.25),Vector2(0.26,0.21),Vector2(0.33,0.10),
		Vector2(0.34,-0.08),Vector2(0.27,-0.20),Vector2(0.11,-0.25),Vector2(-0.02,-0.22),
		Vector2(-0.19,-0.12),Vector2(-0.35,-0.16),Vector2(-0.31,-0.08),Vector2(-0.25,-0.05),
		Vector2(-0.27,0.06),Vector2(-0.43,0.09)])
	slab(outline,0,0.095,paint)
	_xf = Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(-0.06,0,0.009))
	drum(Vector3.ZERO,0.147,0.147,0.009,IVORY,20)
	_xf = Transform3D.IDENTITY
	var length := 1.24 if bass else 1.05
	box(-length,-0.054,0.003,length-0.18,0.108,0.045,0x513634)
	box(-length-0.235,-0.058,0,0.24,0.122,0.052,0xe6a66b)
	for j in 15:
		box(-0.21-(length-0.24)*pow(float(j)/15,1.3),-0.051,0.048,0.008,0.104,0.005,METAL)
	for j in (4 if bass else 6):
		var y := (j-(1.5 if bass else 2.5))*(0.022 if bass else 0.015)
		box(-length-0.05,y,0.06,length+0.20,0.005,0.003,IVORY)
		var pin := -length-0.035-(j if bass else j%3)*0.051
		var d := 1.0 if bass or j<3 else -1.0
		bar(Vector3(pin,0.035*d,0.025),Vector3(pin,0.095*d,0.025),0.013,0.014,METAL)
		ball(Vector3(pin,0.099*d,0.025),0.023,IVORY,0.82)
	for x in [-0.185,-0.065,0.095]:
		box(x,-0.065,0.023,0.045,0.13,0.035,METAL if x>0 else DARK)
	for j in 3: ball(Vector3(0.05+0.069*j,-0.154+j*0.022,0.023),0.022,DARK)
	_commit_merged(prop)
	# Correa de damero sobre el hombro.
	for j in 8:
		for i in 2:
			var p := Vector3(0.38-j*0.022,0.96-j*0.054,0.185+j*0.044)
			cbox(p+Vector3(i*0.042,0,0),Vector3(0.046,0.059,0.055),IVORY if (i+j)%2 else DARK)
	_commit_merged(actor.inner)

func _drums() -> void:
	_xf = Transform3D(Basis(Vector3.RIGHT,PI/2),KIT+Vector3(0,0.43,0.47))
	drum(Vector3.ZERO,0.434,0.434,0.5,RED,22)
	drum(Vector3.UP*0.48,0.445,0.445,0.04,METAL,22)
	drum(Vector3.UP*0.52,0.405,0.405,0.01,DARK,22)
	_xf = Transform3D.IDENTITY
	for s in [-1,1]:
		var f := float(s)
		bar(KIT+Vector3(0.2*f,0.18,1.014),KIT+Vector3(-0.2*f,0.64,1.014),0.115,0.026,RED)
		for j in 2:
			var p := KIT+Vector3(f*(0.25+0.48*j),0.72-0.33*j,0.62-0.35*j)
			drum(p,0.215,0.215,0.27,RED)
			for y in [0,0.248]: drum(p+Vector3.UP*y,0.22,0.22,0.033,METAL)
			drum(p+Vector3.UP*0.28,0.20,0.20,0.007,IVORY)
			drum(p-Vector3.UP*p.y+Vector3.UP*KIT.y,0.018,0.018,p.y-KIT.y,METAL)
		var stand := KIT+Vector3(f*0.9,0,0.57)
		var height := 1.31+0.12*f
		drum(stand,0.017,0.017,height,METAL)
		for j in 3:
			bar(stand+Vector3.UP*0.25,stand+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/3)*0.21,0.018,0.018,METAL)
		_commit()
		var cym := Node3D.new()
		cym.position = stand+Vector3.UP*height
		add_child(cym)
		cymbals.append(cym)
		drum(Vector3.ZERO,0.37,0.07,0.071,0xf7b631,20)
		drum(Vector3.DOWN*0.013,0.37,0.37,0.015,0xffdb77,20)
		drum(Vector3.UP*0.068,0.025,0.025,0.065,DARK)
		_commit_merged(cym)
		var stick := Node3D.new()
		members[3].inner.add_child(stick)
		sticks.append(stick)
		drum(Vector3.DOWN*0.08,0.021,0.015,0.53,0xffda98,8)
		ball(Vector3.UP*0.45,0.024,IVORY)
		_commit_merged(stick)

func _move_head(n,turn: float,pitch: float,lean: float) -> void:
	var b := Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,lean)
	var pivot := Vector3.UP*1.14
	n.neck.transform = Transform3D(b,pivot-b*pivot)

func play(t: float,beat: float,energy: float,chant: float,clap: float) -> void:
	var live := 1.0-smoothstep(146.84,147.45,t)
	var play_now := live*(1.0-chant)
	var nod := sin(beat)*energy
	var pump := 0.5-0.5*cos(beat)
	for i in members.size():
		var n = members[i]
		n.set_blink(smoothstep(0.09,0,absf(fmod(t+i*1.7,4.26)-2.4)))
		n.vis.position.y = maxf(0,(pump-0.56)*0.46)*energy*live if i in [1,2] else 0.0
		n.vis.rotation.z = 0.064*sin(beat*0.5+i)*energy*live
		_move_head(n,0.23*sin(t*1.71+i),0.06+nod*0.18*live,0.055*cos(beat*0.5+i)*live)
		if i<2:
			var prop = axes[i]
			prop.position = Vector3(0.25,0.535+0.024*nod,0.505)
			prop.rotation.z = -0.31-0.078*sin(beat*0.5)*play_now-0.12*chant
			var fret := -0.72-0.17*cos(beat*0.25)
			var left: Vector3 = prop.transform*Vector3(fret,-0.015,0.053)
			var right: Vector3 = prop.transform*Vector3(-0.08,0.025+sin(beat*2.0)*0.09*play_now,0.085)
			if i==0:
				n.rotation.y = 0.12+0.12*sin(t*1.84)
				n.vis.position.z = chant*0.42
				n.vis.rotation.x = 0.13*chant
				var dock := Transform3D(Basis(Vector3.RIGHT,-0.65),EDDY+Vector3(0.20,1.09,0.61))
				var rest: Transform3D = n.inner.global_transform.affine_inverse()*global_transform*dock
				var raised := Transform3D(Basis(Vector3.RIGHT,1.13),Vector3(0.35,1.43,0.90))
				mic.transform = rest.interpolate_with(raised,chant)
				var grip := smoothstep(111.75,112.1,t)*(1-smoothstep(121.42,121.74,t))
				right = right.lerp(mic.position-0.05*mic.basis.y,grip)
				right = right.lerp(Vector3(0.58,1.65,0.18),clap)
			else:
				n.rotation.y = -0.32+0.22*sin(beat*0.25)
				right = right.lerp(Vector3(0.64,1.51+0.23*pump,0.25),chant)
			n.box_hands(left,right)
		elif i==2:
			n.rotation.y = 0.41*sin(t*1.47)
			var rest := maxf(chant,1.0-live)
			var m := Vector3(0.055,1.07,0.56).lerp(Vector3(-0.14,0.65,0.58),rest)
			vocal_mic.position = m+Vector3(0,0.082,-0.05)
			vocal_mic.rotation.x = -0.9
			var fist := maxf(maxf(chant,clap),smoothstep(0.64,0.89,energy))
			n.box_hands(Vector3(-0.52,0.72,0.18).lerp(Vector3(-0.58,1.62+0.19*pump,0.08),fist),m)
		else:
			for j in 2:
				var s := float(j*2-1)
				var strike := (0.5+0.5*s*nod)*live
				var crash := smoothstep(0.65,0.99,sin(beat*0.25+s*PI/2))*live
				var p := Vector3(s*(0.39+0.38*crash),1.09+0.27*strike+0.28*crash,0.41)
				(n._hl if j==0 else n._hr).position = p
				sticks[j].position = p
				sticks[j].rotation = Vector3(1.95-strike*1.74,0,0.16*s)
				cymbals[j].rotation.z = 0.15*s+0.16*sin(t*32)*crash
