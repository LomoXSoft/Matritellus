extends "res://scripts/adorno_reyes.gd"
## Dos vecinos por camello. El +Z mira en el sentido de la marcha.
const Murmur = preload("res://scripts/murmullo.gd")
const BEAT := preload("res://scripts/estrella_cabalgata.gd").BEAT
const SPACING := 5.65
const GOLD := 0xffc539
const LAMP := 0xffed96
const CREAM := 0xfff0cc
const INK := 0x392027
const COATS := [0xd48a42,0xf2bb72,0xaa6037]
const CLOTH := [0xb82242,0x087d82,0x533084]
const STRIPE := [0x158e87,0x9a2551,0x1e67a0]
const SHOES := [0xc33429,0x194479,0x159582,0x71304e,0x252d40,0xdc5531]
var herd := []
var march := preload("res://scripts/altavoz_cabalgata.gd").new()
var request := Murmur.new()
var spoken := -1

func _joint(parent: Node3D,at := Vector3.ZERO) -> Node3D:
	var joint := Node3D.new()
	parent.add_child(joint)
	joint.position = at
	return joint

func build() -> void:
	for key in [LAMP,GOLD]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Parts.col(key)
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		_mats[key] = mat
	for i in 3:
		var root := _joint(self)
		var cloth := _joint(root)
		var neck := _joint(root)
		var face := _joint(neck,Vector3(0,1.14,0.42))
		var chin := _joint(face,Vector3(0,-0.175,0.252))
		var tail := _joint(root)
		_saddle(cloth,i)
		_profile(neck,face,chin,i)
		bar(Vector3.ZERO,Vector3(0,-0.49,-0.17),0.076,0.074,COATS[i])
		ball(Vector3(0,-0.51,-0.18),0.103,INK,1.48)
		_commit_merged(tail)
		var feet := []
		for j in 4:
			var shoe := _joint(root)
			var col: int = SHOES[i*2+j/2]
			drum(Vector3.UP*0.117,0.103,0.129,0.68,0x293d5c if j<2 else 0x36557b)
			drum(Vector3.UP*0.165,0.122,0.115,0.074,0x617ea0)
			_xf = Transform3D(Basis.from_scale(Vector3(0.94,1,1.48)),Vector3(0,0,0.056))
			ball(Vector3.UP*0.057,0.154,CREAM,0.354)
			ball(Vector3.UP*0.11,0.151,col,0.61)
			for k in 2:
				cbox(Vector3(0,0.197-k*0.017,0.04+k*0.04),Vector3(0.147,0.019,0.022),CREAM)
			_xf = Transform3D.IDENTITY
			_commit_merged(shoe)
			feet.append(shoe)
		herd.append({"root":root,"cloth":cloth,"neck":neck,"face":face,"chin":chin,"tail":tail,"feet":feet})
	add_child(request)
	request.width = 530
	request.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	request.hide()
	march.install(self,_percussion(),1.03)

# Perfil de la tela tensa sobre los dos aros. Las franjas siguen el mismo contorno.
func _rim(a: float,h: float) -> Vector3:
	var w := sin(a)
	var z := cos(a)
	var r := 1.0+0.025*cos(a*16)*maxf(1.0-h,0.0)
	return Vector3(signf(w)*pow(absf(w),0.57)*0.661*r,h,signf(z)*pow(absf(z),0.71)*1.31*r)

func _saddle(node: Node3D,i: int) -> void:
	var coat: int = COATS[i]
	var cloth: int = CLOTH[i]
	var trim: int = STRIPE[i]
	var heights := [0.48,0.541,0.65,0.70,1.15,1.22,1.33,1.485]
	var fabric := [GOLD,trim,CREAM,cloth,GOLD,trim,coat]
	for j in 32:
		var a := TAU*j/32
		var b := TAU*(j+1)/32
		var normal := Vector3(sin((a+b)*0.5),0,cos((a+b)*0.5))
		for k in fabric.size():
			var lo: float = heights[k]
			var hi: float = heights[k+1]
			quad(_rim(a,lo),_rim(b,lo),_rim(b,hi),_rim(a,hi),fabric[k],normal)
		tri(_rim(a,1.485),_rim(b,1.485),Vector3.UP*1.67,coat,Vector3.UP)
		if j%2==0:
			var p := _rim(a,0.462)
			ball(p,0.053,LAMP)
			drum(p-Vector3.UP*0.135,0.063,0.025,0.105,cloth if j%4 else GOLD,7)
	_xf = Transform3D(Basis.from_scale(Vector3(1,1,1.96)),Vector3.ZERO)
	ball(Vector3.UP*1.387,0.672,coat,0.54,20,10)
	_xf = Transform3D.IDENTITY
	for side in [-1,1]:
		for j in 5:
			var z := (j-2)*0.413
			var x: float = side*(0.697-0.058*pow(absf(z),3))
			var p := Vector3(x,0.93,z)
			var up := Vector3.UP*0.183
			var across := Vector3.BACK*0.166
			var n: Vector3 = Vector3.RIGHT*side
			quad(p-up,p+across,p+up,p-across,CREAM if j%2 else GOLD,n)
			ball(p+n*0.015,0.062,trim)
	for j in 2:
		var z := -0.544 if j==0 else 0.409
		ball(Vector3(0,1.645,z),0.502,coat,1.21)
		ball(Vector3(0,1.742,z),0.476,cloth,1.1)
		ball(Vector3(0,1.894,z),0.403,trim,0.96)
	# Paquetes sobre las jorobas y un lazo a cada lado.
	for j in 3:
		var x: float = [-0.241,0.231,0.024][j]
		var p := Vector3(x,[2.23,2.24,2.593][j],-0.478)
		var col: int = [trim,0xb82438,0x2858a1][j]
		cbox(p,Vector3(0.455,0.35,0.5),col)
		cbox(p,Vector3(0.081,0.367,0.52),GOLD)
		cbox(p,Vector3(0.468,0.362,0.075),GOLD)
		for side in [-1,1]:
			ball(p+Vector3(0.078*side,0.21,0),0.084,GOLD,0.65)
	_commit_merged(node)

func _profile(neck: Node3D,face: Node3D,chin: Node3D,i: int) -> void:
	var coat: int = COATS[i]
	var cloth: int = CLOTH[i]
	# Cuello curvo de cartón y collar de cascabeles.
	ball(Vector3(0,0.091,0),0.411,coat,0.64)
	var rings := [Vector3(0,0,0.405),Vector3(0.25,0.065,0.357),Vector3(0.52,0.191,0.287),
		Vector3(0.65,0.247,0.29),Vector3(0.82,0.317,0.268),Vector3(1.17,0.424,0.328)]
	for j in rings.size()-1:
		var p: Vector3 = rings[j]
		var q: Vector3 = rings[j+1]
		for k in 16:
			var a := Vector3(sin(k*PI/8),0,cos(k*PI/8))
			var b := Vector3(sin((k+1)*PI/8),0,cos((k+1)*PI/8))
			var lo := Vector3(0,p.x,p.y)
			var hi := Vector3(0,q.x,q.y)
			quad(lo+a*p.z,lo+b*p.z,hi+b*q.z,hi+a*q.z,cloth if j==2 else coat,(a+b).normalized())
	for k in 9:
		var a := TAU*k/9
		ball(Vector3(0.313*sin(a),0.556,0.206+0.313*cos(a)),0.065,LAMP)
	_commit_merged(neck)
	ball(Vector3.ZERO,0.476,coat,1.06,20,12)
	ball(Vector3(0,-0.095,0.409),0.39,0xffd294,0.661,18)
	ball(Vector3(0,-0.208,0.463),0.314,INK,0.243)
	for side in [-1,1]:
		var ear := Vector3(0.415*side,0.407,-0.088)
		_xf = Transform3D(Basis(Vector3.BACK,-side*0.54),ear)
		ball(Vector3.ZERO,0.139,coat,1.71)
		ball(Vector3.BACK*0.052,0.1,0xd66d59,1.54)
		_xf = Transform3D.IDENTITY
		var eye := Vector3(side*0.283,0.103,0.318)
		ball(eye,0.154,CREAM,1.16)
		ball(eye+Vector3(side*0.04,0,0.059),0.112,INK,1.22)
		ball(eye+Vector3(side*0.071,0.045,0.149),0.04,0xffffff)
		bar(eye+Vector3(-0.088,0.201,-0.058),eye+Vector3(0.088,0.196+0.031*side,-0.058),0.045,0.039,INK)
		ball(Vector3(0.147*side,-0.063,0.759),0.054,INK,0.674)
		bar(Vector3(side*0.403,0.294,-0.11),Vector3(side*0.416,-0.14,0.232),0.089,0.052,cloth)
		ball(Vector3(side*0.436,-0.113,0.209),0.082,GOLD)
		for j in 3:
			ball(Vector3(side*0.443,-0.194-j*0.079,0.204),0.055,LAMP if j==0 else cloth,1.21)
	drum(Vector3.UP*0.331,0.381,0.311,0.113,cloth,20)
	drum(Vector3.UP*0.421,0.329,0.304,0.041,GOLD,20)
	ball(Vector3(0,0.382,0.355),0.094,LAMP)
	for k in 4:
		ball(Vector3(0.081*sin(k*1.4),0.483+k*0.076,-0.093*k),0.112,cloth if k<3 else GOLD,1.26)
	_commit_merged(face)
	ball(Vector3(0,-0.105,0.207),0.304,0xe9a869,0.443,16)
	ball(Vector3(0,-0.041,0.221),0.276,INK,0.299)
	ball(Vector3(0,-0.034,0.407),0.123,0xe6786e,0.474)
	_commit_merged(chin)

func _pose(route,s: float,i: int,seconds: float,figure: float,moving: bool) -> void:
	var camel: Dictionary = herd[i]
	var p: Vector2 = route.point(s)
	var f: Vector2 = route.forward(s)
	var phase := seconds/BEAT-i*0.71
	var side := 1.0 if i==1 else -1.0
	var rocking := sin(phase*PI)
	var sway := sin(phase*PI*0.5)
	var bow := smoothstep(0.55,3.2,figure)*(1.0-smoothstep(7.5,10.5,figure))
	var greeting := bow if i==1 else bow*0.44
	var late := smoothstep(2.5,4.7,figure)*(1.0-smoothstep(6.7,9.3,figure)) if i==1 else 0.0
	var offset := side*0.39
	p += f.orthogonal()*offset
	var root: Node3D = camel.root
	root.position = Vector3(p.x,MapData.foot(p),p.y)
	root.rotation.y = atan2(f.x,f.y)
	var cloth: Node3D = camel.cloth
	# El delantero planta los pies. El de atrás avanza otro medio metro bajo la manta.
	var bounce := 0.035*rocking
	cloth.position = Vector3(0.038*sway,bounce-0.085*greeting,0.28*late)
	cloth.rotation = Vector3(0.095*greeting+0.013*sway,0.0,0.036*sway+0.055*late)
	cloth.scale = Vector3(1+0.105*late,1.0,1.0-0.213*late)
	camel.tail.position = cloth.transform*Vector3(0,1.233,-1.288)
	camel.tail.rotation = Vector3(0.11*rocking,0,0.57*sway)
	camel.neck.position = Vector3(0,1.37+bounce-0.17*greeting,0.948)
	camel.neck.rotation = Vector3(0.075+0.038*rocking+greeting*0.97,side*(0.147+0.189*sway+0.71*bow),0)
	camel.face.rotation = Vector3(-0.02-0.79*greeting+0.069*sway,side*(0.22*bow+0.109*rocking),0.077*sway)
	camel.chin.rotation.x = 0.024+0.26*(1.0+sin(phase*PI*1.5))+late*0.177
	for j in 4:
		var rear := j>=2
		var leg := 1.0 if j%2==0 else -1.0
		var stride := s*TAU/1.49+i+float(rear)*0.43
		var walk := 1.0 if moving else 0.0
		if rear and late>0:
			stride = TAU*late
			walk = sin(late*PI)
		var step := sin(stride)*walk*leg
		var up := maxf(0,cos(stride)*leg)*walk
		var foot: Node3D = camel.feet[j]
		foot.position = Vector3(leg*(0.173+greeting*0.045),up*0.144,(-0.79+late*0.56 if rear else 0.79)+step*0.211)
		foot.rotation = Vector3(0.121*step,0.133*leg,0.0)

# Un compás de caja y bombo, otro de respuesta. Los cascabeles se adelantan a la esquina.
func _percussion() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 16000
	sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sound.loop_end = roundi(8*BEAT*sound.mix_rate)
	var mix := PackedFloat32Array()
	mix.resize(sound.loop_end)
	var rng := RandomNumberGenerator.new()
	rng.seed = 105
	for k in 16:
		var start := roundi(k*BEAT*sound.mix_rate*0.5)
		var bass := k in [0,4,7,8,12,13]
		var snare := k in [2,6,10,14,15]
		var tone := 1.054 if k%2 else 1.0
		var prev := 0.0
		for j in 4600:
			var t := j/16000.0
			var noise := rng.randf_range(-1,1)
			var v := sin(TAU*2331*t*tone)+0.57*sin(TAU*3801*t)+0.32*sin(TAU*5794*t*tone)
			v = (v+0.84*(noise-prev))*exp(-24*t)*(0.089 if k%2==0 else 0.044)
			if bass: v += (sin(TAU*(87*t-0.72*exp(-56*t)))+0.29*sin(TAU*178*t))*exp(-18*t)*0.64
			if snare: v += (noise+0.47*sin(TAU*227*t))*exp(-29*t)*0.45
			prev = noise
			mix[(start+j)%mix.size()] += v*minf(1.0,t*700)
	var bytes := PackedByteArray()
	bytes.resize(mix.size()*2)
	for j in mix.size():
		bytes.encode_s16(j*2,roundi(mix[j]*26800))
	sound.data = bytes
	return sound

func quiet() -> void:
	march.stop()
	request.hide()
	spoken = -1

func _line_text(i: int) -> String:
	return Loc.t("na_camel"+str(i))

func _murmur(seconds: float,figure: float,stop: int,dt: float,nearby: bool) -> void:
	request.hide()
	var line := -1
	var age := 0.0
	var rear := true
	if figure>=0:
		age = figure*BEAT
		if stop==1:
			rear = age>=2.0
			line = 2 if rear else 1
			if rear: age -= 2.0
		else:
			age -= 1.14
			line = 3 if stop==2 else 0
			rear = stop==2
	else:
		# También se les oye discutir entre paradas.
		age = fposmod(seconds,36.0)-11.0
		if age>=0 and age<4.2:
			rear = age>=1.8
			line = 2 if rear else 1
			if rear: age -= 1.8
	if not nearby or line<0 or age<0 or age>3.5:
		spoken = -1
		return
	var anchor: Vector3 = herd[1].cloth.to_global(Vector3(0,3.02,-0.71 if rear else 0.89))
	var camera := get_viewport().get_camera_3d()
	if camera and camera.global_position.distance_squared_to(anchor)<18*18 and not camera.is_position_behind(anchor) and camera.get_viewport().get_visible_rect().has_point(camera.unproject_position(anchor)):
		var screen := get_viewport().get_visible_rect().size
		request.text = _line_text(line)
		request.follow(camera,anchor,Rect2(screen*Vector2(0.04,0.19),screen*Vector2(0.92,0.69)),25.0)
	var beat := floori(age*7.0)
	var voice := line*100+beat
	if dt>0 and spoken!=voice and beat<[16,7,10,18][line]:
		Sfx.voice("aeioaeo"[beat%7],"adult_m",0.86 if rear else 1.14)
	spoken = voice

func perform(route,s: float,seconds: float,rest: float,stop: int,night: float,dt: float,gap: float,free: bool,rolling: bool) -> void:
	var figure := rest/BEAT
	for i in 3:
		_pose(route,s-i*SPACING,i,seconds,figure,rest<0 and rolling)
	_mats[LAMP].emission_energy_multiplier = 0.18+2.35*night
	_mats[GOLD].emission_energy_multiplier = 0.09+0.43*night
	_murmur(seconds,figure,stop,dt,free and gap<13.0)
	march.position = herd[1].root.position+Vector3.UP*1.03
