extends "res://scripts/adorno_reyes.gd"
## La portadora y cuatro parejas. El tiempo de la coreografía viene del recorrido.
const BEAT := 60.0/128.0
const REST := 12.0*BEAT
const GOLD := 0xffb519
const LIGHT := 0xffec71
const PINK := 0xc52d54
const TEAL := 0x156485
const BLUE := 0x20396b
const CREAM := 0xfff0cc
const TIPS := 0xfff9cd
const ROD := 0xffd321
const PAIRS := 4
var leader
var kids := []
var sticks := []
var staff := Node3D.new()
var paper := Node3D.new()
var song := preload("res://scripts/altavoz_cabalgata.gd").new()
var clack := AudioStreamPlayer3D.new()
var last_hit := -1
var was_still := false

func build(parade) -> void:
	for key in [GOLD,LIGHT,TIPS,ROD]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Parts.col(key)
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		_mats[key] = mat
	leader = parade._actor(8,BLUE,0.98,"")
	add_child(staff)
	_dress(leader,true)
	_standard()
	for i in PAIRS*2:
		var row := i/2
		var n = parade._actor(26 if i==3 else i+14,TEAL if row%2==0 else BLUE,[0.81,0.75,0.83,0.79,0.73,0.82,0.89,0.87][i],"")
		kids.append(n)
		_dress(n,false)
		var baton := Node3D.new()
		add_child(baton)
		sticks.append(baton)
		drum(Vector3.DOWN*0.19,0.037,0.037,0.32,0x793f2c)
		drum(Vector3.UP*0.12,0.053,0.046,0.88,ROD)
		for y in [-0.2,0.12,0.91]:
			drum(Vector3.UP*y,0.058,0.058,0.055,GOLD)
		ball(Vector3.UP*1.01,0.082,TIPS)
		ball(Vector3.DOWN*0.21,0.062,PINK)
		_commit_merged(baton)
	var tune: AudioStream = load("res://assets/navidad/desfile_copos.ogg") if parade.noel else load("res://assets/navidad/desfile_estrella.ogg")
	song.install(self,tune,1.25)
	clack.stream = _wood()
	clack.unit_size = 6.5
	clack.max_distance = 31.0
	clack.volume_db = -6
	add_child(clack)

# Dos caras de papel plegado, con una arista desde el centro hasta cada punta.
func _folds(center: Vector3,r: float,big: bool) -> void:
	for j in 10:
		var a := PI*j/5
		var b := PI*(j+1)/5
		var p := center+Vector3(sin(a),cos(a),0)*r*(1.0 if j%2==0 else 0.46)
		var q := center+Vector3(sin(b),cos(b),0)*r*(0.46 if j%2==0 else 1.0)
		for side in [-1,1]:
			var peak: Vector3 = center+Vector3.BACK*side*r*0.287
			var normal: Vector3 = (p-peak).cross(q-peak).normalized()*(-side)
			tri(peak,p,q,LIGHT if j%2==0 else GOLD,normal)
		if big:
			bar(p,q,0.044,0.044,0xd58418)
			ball(p,0.048 if j%2==0 else 0.027,TIPS)
			for k in 3:
				ball(p.lerp(q,(k+1)*0.25),0.024,TIPS)

func _dress(n,front: bool) -> void:
	# La cinta y la insignia se vuelven con la cabeza. El chal va sobre el abrigo.
	drum(Vector3.UP*1.595,0.487,0.441,0.097,0xa72847 if front else 0x1e5484)
	drum(Vector3.UP*1.678,0.45,0.44,0.033,GOLD)
	_folds(Vector3(0,1.694,0.479),0.169 if front else 0.116,false)
	_commit_merged(n.neck)
	drum(Vector3.UP*0.894,0.382,0.349,0.126,CREAM)
	drum(Vector3.UP*0.866,0.389,0.386,0.046,GOLD)
	drum(Vector3.UP*0.304,0.456,0.452,0.053,GOLD)
	drum(Vector3.UP*0.365,0.45,0.448,0.024,CREAM)
	_folds(Vector3(0,0.652,0.392),0.151,false)
	var end := 0.25 if front else 0.47
	var cloth := PINK if front else 0x429bb6
	for j in 7:
		var a := (j-3.5)/3.5
		var b := (j-2.5)/3.5
		var l := Vector3(a*0.51,end+0.07*absf(a),-0.62+0.25*a*a)
		var r := Vector3(b*0.51,end+0.07*absf(b),-0.62+0.25*b*b)
		var u := Vector3(a*0.32,0.97,-0.36+0.15*a*a)
		var v := Vector3(b*0.32,0.97,-0.36+0.15*b*b)
		quad(l,r,v,u,cloth,Vector3.FORWARD)
		quad(u,v,r,l,cloth,Vector3.BACK)
		bar(l,r,0.036,0.036,GOLD)
	_commit_merged(n.inner)

func _standard() -> void:
	# La vara pivota sobre la mano inferior de la portadora.
	drum(Vector3.DOWN*0.51,0.041,0.041,2.77,0x894720)
	for h in [-0.52,0.13,0.57,1.54]:
		drum(Vector3.UP*h,0.065,0.065,0.083,GOLD)
	for side in [-1,1]:
		var middle := Vector3(0,1.58,0)
		var corner := Vector3(0.39*side,1.29,-0.075)
		var tip := Vector3(0.29*side,0.87,-0.16)
		bar(middle,corner,0.16,0.045,PINK)
		bar(corner,tip,0.16,0.045,PINK)
		bar(tip,tip.lerp(corner,0.12),0.171,0.056,GOLD)
	ball(Vector3.UP*1.59,0.128,GOLD)
	_commit_merged(staff)
	staff.add_child(paper)
	paper.position.y = 2.45
	_folds(Vector3.ZERO,0.976,true)
	_commit_merged(paper)

# Dos resonancias cortas y el ataque de la madera. Sin muestra externa.
func _wood() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	var bytes := PackedByteArray()
	bytes.resize(5292)
	for i in 2646:
		var t := float(i)/sound.mix_rate
		var v := (sin(TAU*773*t)+0.58*sin(TAU*1364*t))*exp(-58*t)
		v += sin(TAU*(3700-61000*t)*t)*exp(-255*t)
		bytes.encode_s16(i*2,roundi(v*12200))
	sound.data = bytes
	return sound

func quiet() -> void:
	song.stop()
	clack.stop()
	last_hit = -1

# Las puntas son dos bolas de 8 cm. Las dos manos están a distinta altura.
# El encuentro se resuelve en la perpendicular al segmento entre los puños.
func _touch(a: Node3D,b: Node3D,amount: float) -> void:
	var axis := b.position.direction_to(a.position)
	var up := Vector3.UP.slide(axis).normalized()
	var reach := a.position.distance_to(b.position)*0.5-0.082
	var rise := sqrt(maxf(0,1.01*1.01-reach*reach))
	a.quaternion = a.quaternion.slerp(Quaternion(Vector3.UP,(up*rise-axis*reach).normalized()),amount)
	b.quaternion = b.quaternion.slerp(Quaternion(Vector3.UP,(up*rise+axis*reach).normalized()),amount)

func perform(route,s: float,seconds: float,rest: float,night: float,dt: float,audible: bool) -> void:
	var beat := seconds/BEAT
	var still := rest>=0.0
	var figure := clampf(rest/BEAT,0,12)
	var fan := smoothstep(0,1.75,figure)*(1.0-smoothstep(10.25,12,figure))
	var p: Vector2 = route.point(s)
	var f: Vector2 = route.forward(s)
	leader.position = Vector3(p.x,MapData.foot(p),p.y)
	leader.rotation.y = atan2(f.x,f.y)
	leader.anim(not still,dt,3.8)
	leader.neck.rotation.y = 0.48*sin(beat*0.57)
	var tilt := 0.058+0.036*sin(beat*PI*0.5)+fan*0.058*sin(figure*PI*0.5)
	staff.rotation = Vector3(0.0,leader.rotation.y,tilt)
	var hand := Vector3(0.55,0.69,0.48)
	staff.position = leader.inner.to_global(hand)
	leader.box_hands(Vector3(-0.49,0.74,0.22+0.17*sin(beat*PI)),hand.lerp(leader.inner.to_local(staff.to_global(Vector3.UP*0.38)),0.65))
	paper.rotation.y = 0.39*sin(beat*0.48)+TAU*smoothstep(3,8,figure)
	_mats[GOLD].emission_energy_multiplier = 0.13+0.36*night
	_mats[LIGHT].emission_energy_multiplier = 0.18+0.72*night
	_mats[TIPS].emission_energy_multiplier = 0.53+2.6*night
	_mats[ROD].emission_energy_multiplier = 0.25+1.6*night
	var rhythm := figure if still else beat
	var meet := 1.0-smoothstep(0.0,0.64,absf(wrapf(rhythm,-1.0,1.0)))
	if still: meet *= fan
	for row in PAIRS:
		var at := s-3.4-row*2.52
		var center: Vector2 = route.point(at)
		var dir: Vector2 = route.forward(at)
		var pulse := beat-row*0.32
		var swing := sin(PI*pulse*0.5)
		var arch := fan*(0.5+0.5*cos(PI*figure))
		var offset := lerpf(1.02+0.13*swing,1.19,fan)
		for j in 2:
			var side := 1.0 if j==0 else -1.0
			var k := row*2+j
			var n = kids[k]
			var pos := center+dir.orthogonal()*side*offset
			n.position = Vector3(pos.x,MapData.foot(pos),pos.y)
			n.rotation.y = atan2(dir.x,dir.y)+side*(0.14*swing-fan*0.72)
			n.anim(not still,dt,3.7)
			n.neck.rotation.y = side*(0.35*cos(PI*pulse*0.25)+0.25*fan)
			var grip := Vector3(-side*0.55,1.04+0.26*swing,0.48)
			grip.y = lerpf(grip.y,1.37,meet)
			grip = grip.lerp(Vector3(-side*0.4,1.38+0.19*arch,0.61),fan)
			var arm = n._hl if j==0 else n._hr
			arm.position = grip
			var stick = sticks[k]
			stick.position = n.inner.to_global(grip)
			stick.rotation = Vector3(0.15,atan2(dir.x,dir.y),side*lerpf(0.22+0.32*swing,-0.46+1.16*arch,fan))
		if meet>0: _touch(sticks[row*2],sticks[row*2+1],meet)
	song.position = (kids[2].position+kids[3].position)*0.5+Vector3.UP*1.25
	if not audible:
		if last_hit>=0: clack.stop()
		last_hit = -1
		return
	var hit := floori(rhythm/2)
	if hit==last_hit+1 and last_hit>=0 and still==was_still and meet>0.8:
		clack.position = kids[2].position+Vector3.UP*1.25
		clack.pitch_scale = 1.0 if hit%2==0 else 1.11
		clack.play()
	last_hit = hit
	was_still = still
