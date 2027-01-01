extends Node3D
## Temporary bar props. One local unit is one metre. The rim is at y=0.36.
const Fair = preload("res://scripts/feria_mazo.gd")
const Parts = preload("res://scripts/parts.gd")
const SODA := [0x67240f,0xf67b18,0xf9d960]
const LABEL := [0xc93130,0xf2811e,0x6bb845]
const CUP := Vector3(0,0,0.18)
var cup
var fill
var foam
var stream
var bottles := []
var cubes := []
var bubbles := []
var drops := []
var actions := []
var elapsed := 0.0
var active := -1
var shake := 0.0
var mix := Color.BLACK
var height := 0.0
var from_height := 0.0
var old_mix := Color.BLACK
var has_ice := false
var has_cola := false
var fizzy := false
var cue_played := false
var double := false
var sounds := {}

func _piece(parent,kind: String,hex: int,at: Vector3,size: Vector3,alpha := 1.0) -> MeshInstance3D:
	var part := Fair.part(parent,kind,hex,at,size)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if alpha<1:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(Parts.col(hex),alpha)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.22
		mat.cull_mode = BaseMaterial3D.CULL_BACK
		part.material_override = mat
	return part

func _round(parent,kind: String,hex: int,y: float,r: float,h: float,alpha := 1.0) -> MeshInstance3D:
	return _piece(parent,kind,hex,Vector3.UP*y,Vector3(r,h,r),alpha)

func _bottle_pos(i: int) -> Vector3:
	return Vector3(-0.74+i*0.205,0.0,0.32)

func build() -> void:
	# Leave the wood visible around a dark rubber drip mat.
	_piece(self,"box",0x182338,Vector3(0,0.006,0.06),Vector3(0.52,0.012,0.80))
	for side in [-1,1]:
		_piece(self,"box",0x32d4ce,Vector3(0.235*side,0.014,0.06),Vector3(0.012,0.005,0.78))
	for i in 3:
		var b := Fair.group(self,_bottle_pos(i))
		bottles.append(b)
		_round(b,"cyl",SODA[i],0.152,0.086,0.30)
		_round(b,"ball",SODA[i],0.295,0.086,0.070)
		_round(b,"cyl",SODA[i],0.38,0.039,0.124)
		_round(b,"cyl",0xfff1cf,0.175,0.088,0.163)
		_round(b,"cyl",LABEL[i],0.175,0.089,0.134)
		_round(b,"ring",0xffe6bb,0.44,0.046,0.045)
		var badge := _round(b,"cyl",0xfff3d9,0.175,0.051,0.012)
		badge.rotation.x = PI/2
		badge.position.z = 0.087
		var mark := _round(b,"cyl",SODA[i],0.175,0.034,0.014)
		mark.position.z = 0.095
		mark.rotation.x = PI/2
	var bucket := Fair.group(self,Vector3(0.48,0,0.145))
	_round(bucket,"cyl",0x71899a,0.106,0.172,0.21)
	_round(bucket,"ring_thin",0xd5e9f4,0.21,0.185,0.173)
	_round(bucket,"cyl",0x28384a,0.211,0.16,0.009)
	for i in 6:
		var ice = _piece(bucket,"box",0xd0f9ff,Vector3(0.097*cos(1.3*i),0.226+0.044*float(i==5),0.097*sin(1.3*i)),Vector3.ONE*0.092,0.85)
		ice.rotation = Vector3(0.23,i*0.94,i*0.31)
	bottles.append(bucket)
	cup = Fair.group(self,CUP)
	_round(cup,"cyl",0xd4f8ff,0.19,0.146,0.34,0.13)
	_round(cup,"cyl",0xc8e7f2,0.028,0.146,0.025,0.72)
	_round(cup,"ring_thin",0xd1efff,0.36,0.149,0.093)
	_round(cup,"ring_thin",0xe7fbff,0.037,0.147,0.078)
	_piece(cup,"box",0xe8feff,Vector3(-0.094,0.21,0.113),Vector3(0.011,0.176,0.003),0.68)
	fill = _round(cup,"cyl",SODA[0],0.04,0.135,0.01,0.95)
	foam = _round(cup,"cyl",0xffdaad,0.04,0.135,0.016)
	for i in 3:
		var cube = _piece(cup,"box",0xcaf7ff,Vector3.ZERO,Vector3.ONE*0.095,0.86)
		cube.rotation = Vector3(i*0.52,0.48+i*1.35,0.16+i*0.1)
		cubes.append(cube)
	for i in 8:
		bubbles.append(_round(cup,"ball",0xffeacf,0.1,0.01,0.01,0.8))
	stream = _round(self,"cyl",SODA[0],0.5,0.021,0.2,0.87)
	for i in 2:
		drops.append(_round(self,"ball",SODA[0],0.5,0.019,0.028))
	reset_cup()

func reset_cup() -> void:
	actions.clear()
	home()
	cup.position = CUP
	cup.rotation = Vector3.ZERO
	fill.hide()
	foam.hide()
	for b in bubbles+cubes: b.hide()
	height = 0
	has_ice = false
	has_cola = false
	shake = 0

func home() -> void:
	for i in bottles.size():
		var b = bottles[i]
		b.rotation = Vector3.ZERO
		if i<3: b.position = _bottle_pos(i)
		else: b.position.y = 0
	stream.hide()
	for drop in drops: drop.hide()
	active = -1
	elapsed = 0

func pour(k: int,bad: bool,last: bool) -> void:
	actions.append([k,last])
	if bad: shake = 0.29

func refill(k: int) -> void:
	actions.append([k+4,false])

func empty() -> void:
	actions.clear()
	home()
	actions.append([8,false])

func busy() -> bool:
	return active>=0 or not actions.is_empty()

func _begin() -> void:
	var action: Array = actions.pop_front()
	active = action[0]
	fizzy = action[1]
	cue_played = false
	from_height = height
	old_mix = mix
	if active<3:
		mix = Parts.col(SODA[active])
		if height>0: mix = old_mix.lerp(mix,0.50)
		has_cola = has_cola or active==0
		stream.material_override.albedo_color = Color(Parts.col(SODA[active]),0.87)
		for d in drops: d.material_override = Parts.mat(SODA[active])
	elif active==3:
		has_ice = true

func tick(dt: float,clock: float) -> void:
	if active<0 and not actions.is_empty(): _begin()
	shake = maxf(0,shake-dt)
	cup.position.x = sin(shake*61.0)*shake*0.12
	if active>=0:
		elapsed += dt
		var u := minf(elapsed/(0.49 if active<3 else 0.36),1.0)
		if u>=0.26 and not cue_played:
			cue_played = true
			if active<=3 or active==8: _sound("ice" if active==3 else "pour",0.76 if active==8 else 1.0)
			else: Sfx.jingle([440,660],0.07)
		if active<3:
			var b = bottles[active]
			var up := smoothstep(0,0.33,u)*(1.0-smoothstep(0.74,1,u))
			var home_pos := _bottle_pos(active)
			var mouth := (home_pos+Vector3.UP*0.44).lerp(Vector3(0,0.58,0.18),up)
			mouth.y += sin(up*PI)*0.27
			b.rotation.z = -up*2.08
			if fizzy and u>0.42 and u<0.74: b.rotation.z += sin(u*65)*0.09
			b.position = mouth-b.transform.basis.y*0.44
			height = lerpf(from_height,minf(0.25,from_height+(0.122 if double else 0.195)),smoothstep(0.34,0.79,u))
			stream.visible = u>0.32 and u<(0.5 if fizzy else 0.72)
			var bottom := lerpf(0.58,height+0.05,smoothstep(0.32,0.46,u))
			stream.position = Vector3(mouth.x,(mouth.y+bottom)*0.5,mouth.z)
			stream.scale.y = maxf(0.001,mouth.y-bottom)
			for i in 2:
				var fall := (u-0.49-i*0.09)/0.28
				drops[i].visible = fizzy and fall>0 and fall<1
				drops[i].position = Vector3(0,0.58-0.4*fall*fall,0.18)
		elif active==3:
			height = lerpf(from_height,minf(0.265,from_height+0.025),smoothstep(0.56,0.94,u))
		elif active<8:
			bottles[active-4].position.y = sin(u*PI)*0.16
		else:
			var tip := sin(PI*u)
			cup.rotation.z = -1.86*tip
			cup.position.x = 0.06*tip
			cup.position.y = 0.22*tip
			height = lerpf(from_height,0,smoothstep(0.23,0.69,u))
			if u>0.52:
				has_ice = false
				has_cola = false
		if u>=1: home()
	fill.visible = height>0.001
	foam.visible = fill.visible and has_cola
	if fill.visible:
		fill.position.y = 0.04+height/2
		fill.scale.y = height
		fill.material_override.albedo_color = Color(mix,0.94)
		foam.position.y = 0.04+height
	for i in cubes.size():
		var ice = cubes[i]
		ice.visible = has_ice
		if not has_ice: continue
		var fall := clampf((elapsed-0.035*i)/0.28,0,1) if active==3 else 1.0
		var target := Vector3(0.069*cos(2.1*i),maxf(0.10,0.045+height)+sin(clock*6+i)*0.009,0.069*sin(2.1*i))
		ice.position = Vector3(0.48,0.27,-0.035).lerp(target,fall)+Vector3.UP*1.52*fall*(1.0-fall)
	for i in bubbles.size():
		var bubble = bubbles[i]
		bubble.visible = foam.visible
		if bubble.visible:
			var a := i*2.4
			bubble.position = Vector3(0.129*cos(a),0.046+height*fposmod(clock*1.4+i*0.37,1),0.129*sin(a))

func cash() -> void:
	_sound("till")

# Short pitched bubbles or overlapping metallic impacts through the game's
# existing SFX pool. Generated once per sound, independent of the music bus.
func _sound(kind: String,pitch := 1.0) -> void:
	if not sounds.has(kind):
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = Sfx.RATE
		var data := PackedByteArray()
		var n := int(Sfx.RATE*(0.39 if kind=="till" else 0.23))
		data.resize(n*2)
		var rng := RandomNumberGenerator.new()
		rng.seed = 733
		var water := kind=="pour"
		var count := 28 if water else 4
		for j in count:
			var start := int(n*0.7*rng.randf()) if water else int(j*Sfx.RATE*0.043)
			var freq: float = rng.randf_range(340,1430) if water else ([1770,1300,2350,1720][j] if kind=="ice" else [350,430,1490,2235][j])
			var decay := 84.0 if water else (12.0 if kind=="till" and j>=2 else 46.0)
			for i in range(start,mini(n,start+int(4*Sfx.RATE/decay))):
				var s := float(i-start)/Sfx.RATE
				var ph := TAU*freq*s*(1.0+s*5.0 if water else 1.0)
				var wave := sin(ph)+0.4*sin(2.67*ph)+rng.randf_range(-1,1)*exp(-s*260)
				var v := data.decode_s16(2*i)+int((3200 if water else 8800)*wave*exp(-s*decay))
				data.encode_s16(2*i,clampi(v,-32767,32767))
		wav.data = data
		sounds[kind] = wav
	Sfx._play(sounds[kind],-9.0,pitch)
