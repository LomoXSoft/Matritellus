extends "res://scripts/carroza_desfile.gd"
## Tres tronos sobre el mismo remolque. Los dos bajos miran a las aceras.
const Actor = preload("res://scripts/chara.gd")
const Murmur = preload("res://scripts/murmullo.gd")
const Wardrobe = preload("res://scripts/vestuario_reyes.gd")
const NAVY := Wardrobe.NAVY
const BLUE := 0x234188
const GOLD := Wardrobe.GOLD
const TRIM := 0xb57025
const FUR := Wardrobe.FUR
const ROBES := Wardrobe.ROBES
const GEMS := Wardrobe.GEMS
const PERIOD := 2.45
const FLIGHT := 0.79
const COUNT := 4
var wardrobe := Wardrobe.new()
var kings := []
var pages := []
var sweets := []
var song := preload("res://scripts/altavoz_cabalgata.gd").new()
var callout := Murmur.new()
var spoken := -1

var noel := false

func build() -> void:
	chassis(0xb82234 if noel else 0x213677,0x982e31,"duende" if noel else "lana",3)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Parts.col(GOLD)
	brass.emission_enabled = true
	brass.emission = Color("ffac36")
	_mats[GOLD] = brass
	add_child(wardrobe)
	wardrobe._mats = _mats
	_deck()
	for i in 3: _seat(i)
	for i in 4: _page(i)
	for i in COUNT*4: _sweet(i)
	var tune: AudioStream = load("res://assets/navidad/desfile_trineo.ogg") if noel else load("res://assets/navidad/desfile_reyes.ogg")
	song.install(trailer,tune,1.94)
	add_child(callout)
	callout.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	callout.width = 530
	callout.hide()

func _star(at: Vector3,r: float,key: int) -> void:
	var shape := PackedVector2Array()
	for i in 10:
		var a := PI*i/5
		shape.append(Vector2(at.x,at.y)+Vector2(sin(a),cos(a))*r*(0.47 if i%2 else 1.0))
	slab(shape,at.z,0.023,key)

func _deck() -> void:
	cbox(Vector3(0,0.791,0.2),Vector3(2.5,0.565,4.4),NAVY)
	for side in 4:
		var w := 2.52 if side%2==0 else 4.42
		var r := 2.2 if side%2==0 else 1.25
		var count := 5 if side%2==0 else 9
		_xf = Transform3D(Basis(Vector3.UP,side*PI/2),Vector3(0,0,0.2))
		for y in [0.534,1.045]:
			cbox(Vector3(0,y,r),Vector3(w,0.063,0.073),GOLD)
		for j in count:
			var x := w*((j+0.5)/count-0.5)
			if side%2==0 or absf(x+0.2)>0.59:
				_star(Vector3(x,0.79,r+0.034),0.179 if j%2==0 else 0.124,GOLD)
			for k in 3:
				ball(Vector3(x+0.149*(k-1),1.054,r+0.05),0.042,LAMPS,1.0,8,5)
	_xf = Transform3D.IDENTITY
	cbox(Vector3(0,1.082,0.2),Vector3(2.49,0.044,4.42),0x982137)
	# Escalinata con ribetes dorados. Melchor queda una fila por encima.
	for i in 4:
		var front := -0.07+i*0.215
		cbox(Vector3(0,1.234+i*0.273,front),Vector3(2.425,0.273,2.4-front),BLUE if i%2 else NAVY)
		cbox(Vector3(0,1.363+i*0.273,front),Vector3(2.47,0.047,2.434-front),GOLD)
	for side in [-1,1]:
		for z in [-1.832,0.28,2.227]:
			var p := Vector3(side*1.12,1.09,z)
			var height := 1.42 if z>1 else 0.49
			drum(p,0.057,0.052,height,TRIM)
			drum(p+Vector3.UP*(height-0.08),0.11,0.11,0.074,GOLD)
			ball(p+Vector3.UP*height,0.113,LAMPS,1.16)
		for j in 17:
			var a := j/16.0
			ball(Vector3(side*1.12,1.54-sin(a*PI)*0.313,-1.83+a*2.11),0.039,LAMPS)
	# Los presentes sobre la alfombra. Cofre de oro, incensario y vasija.
	var chest := Vector3(0,1.239,-1.622)
	cbox(chest,Vector3(0.543,0.248,0.366),0x782c22)
	cbox(chest+Vector3.UP*0.137,Vector3(0.568,0.042,0.389),GOLD)
	for side in [-1,1]:
		cbox(chest+Vector3.RIGHT*side*0.17,Vector3(0.041,0.264,0.375),TRIM)
		var p := Vector3(side*0.595,1.109,-1.606)
		drum(p,0.147,0.102,0.106,GOLD)
		ball(p+Vector3.UP*0.201,0.164,TRIM if side>0 else 0x268b99,0.9)
		drum(p+Vector3.UP*0.281,0.149,0.135,0.052,GOLD)
		drum(p+Vector3.UP*0.333,0.124,0.047,0.109,TRIM)
		ball(p+Vector3.UP*0.459,0.042,LAMPS)
	ball(chest+Vector3(0,0.064,-0.19),0.048,GOLD)
	for j in 9:
		drum(chest+Vector3(j%3-1,0,floorf(j/3.0)-1)*0.128+Vector3.UP*0.156,0.064,0.064,0.06+0.035*cos(7*j),GOLD,10)
	# La delantera que se ve por encima del conductor.
	cbox(Vector3(0,1.612,2.402),Vector3(2.432,1.014,0.075),BLUE)
	for i in 5:
		_star(Vector3((i-2)*0.452,1.619,2.46),0.274 if i==2 else 0.153,GOLD)
	_commit_merged(trailer)

func _seat(i: int) -> void:
	var seat := Node3D.new()
	trailer.add_child(seat)
	seat.position = [Vector3(0,2.225,1.03),Vector3(0.681,1.11,-0.74),Vector3(-0.681,1.11,-0.74)][i]
	seat.rotation.y = [PI,PI-0.30,PI+0.30][i]
	var robe: int = ROBES[i]
	var back := 1.855 if i==0 else 1.405
	# Respaldo de terciopelo y remate en arco, tachuelas y bola en cada brazo.
	cbox(Vector3(0,0.215,0),Vector3(0.938,0.43,0.82),TRIM)
	cbox(Vector3(0,0.481,0),Vector3(0.956,0.128,0.853),robe)
	cbox(Vector3(0,back*0.5+0.103,-0.548),Vector3(1.055,back-0.052,0.301),GOLD)
	cbox(Vector3(0,back*0.5+0.133,-0.384),Vector3(0.959,back-0.214,0.061),robe)
	for j in 16:
		var a := j*PI/16
		var b := (j+1)*PI/16
		var p := Vector3(0,back,-0.349)
		var u := Vector3(cos(a),sin(a),0)
		var v := Vector3(cos(b),sin(b),0)
		tri(p,p+u*0.48,p+v*0.48,robe,Vector3.BACK)
		quad(p+u*0.47,p+u*0.55,p+v*0.55,p+v*0.47,GOLD,Vector3.BACK)
		ball(p+u*0.505,0.032,LAMPS)
		var rear := p-Vector3.BACK*0.345
		quad(p+u*0.553,p+v*0.553,rear+v*0.553,rear+u*0.553,GOLD,(u+v).normalized())
		tri(rear,rear+u*0.552,rear+v*0.552,GOLD,Vector3.FORWARD)
	_xf = Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	_star(Vector3(0,back-0.44,0.714),0.395,NAVY)
	_star(Vector3(0,back-0.44,0.724),0.277,LAMPS)
	_xf = Transform3D.IDENTITY
	for side in [-1,1]:
		cbox(Vector3(side*0.465,0.662,0),Vector3(0.099,0.425,0.838),GOLD)
		ball(Vector3(side*0.463,0.904,0.392),0.084,GOLD)
		for j in (8 if i==0 else 4):
			ball(Vector3(side*0.501,1.02+j*0.105,-0.362),0.03,LAMPS)
	_commit_merged(seat)
	var n := Actor.new()
	n.merge_ok = true
	var look := wardrobe.costume(i)
	var figure := n.sit(look,false)
	seat.add_child(n)
	n.add_child(figure)
	n.position = Vector3(0,0.285,0.156)
	n.rotation.y = 0.0
	wardrobe.dress(n,i)
	kings.append(n)

func _page(i: int) -> void:
	var n := Actor.new()
	n.merge_ok = true
	var coat: int = 0x1e8048 if noel else ROBES[(i+1)%3]
	n.setup({"skin":[0xf5c69b,0x8e5033,0xe29d6e,0xd3875c][i],"top":1,"shirt":coat,"pants":NAVY,
		"hat":"duende" if noel else "","hair_style":[0,3,2,9][i],"hair":0x422229,"shoes":0x523023})
	n.collision_layer = 0
	n.collision_mask = 0
	add_child(n)
	pages.append(n)
	if not noel: _page_cap(n,coat)
	var side := 1.0 if i%2==0 else -1.0
	drum(Vector3.UP*0.596,0.395,0.381,0.093,GOLD)
	var p := Vector3(-side*0.342,0.443,0.36)
	_sack(n,p)

func _page_cap(n,coat: int) -> void:
	drum(Vector3.UP*1.666,0.475,0.418,0.224,coat,20)
	drum(Vector3.UP*1.664,0.483,0.474,0.066,GOLD,20)
	ball(Vector3.UP*1.872,0.426,coat,0.378)
	_star(Vector3(0,1.816,0.459),0.112,LAMPS)
	for j in 4:
		ball(Vector3(0.208+j*0.047,1.925+j*0.077,0.126-j*0.041),0.108-j*0.012,FUR,1.4)
	_commit_merged(n.neck)

func _sack(n,p: Vector3) -> void:
	ball(p,0.288,0xb78148,1.082)
	drum(p+Vector3.UP*0.207,0.194,0.269,0.129,0xe8c08a)
	drum(p+Vector3.UP*0.273,0.243,0.252,0.058,GOLD)
	for j in 11:
		ball(p+Vector3(sin(2.4*j)*0.149,0.341+0.043*sin(5*j),cos(2.4*j)*0.147),0.065,[GOLD,ROBES[0],FUR,BLUE][j%4])
	_commit_merged(n.inner)

func _sweet(i: int) -> void:
	var c := Node3D.new()
	add_child(c)
	var paper: int = [0xe83848,0x23b7be,0xff8826,0xc244ab][i%4]
	ball(Vector3.ZERO,0.103,paper,0.904)
	drum(Vector3.DOWN*0.017,0.107,0.107,0.034,LAMPS,10)
	for side in [-1,1]:
		_xf = Transform3D(Basis(Vector3.BACK,-side*PI/2),Vector3.ZERO)
		drum(Vector3.UP*0.075,0.025,0.083,0.097,paper,5)
	_xf = Transform3D.IDENTITY
	_commit_merged(c)
	c.hide()
	sweets.append({"model":c,"id":-1,"taken":false,"landed":false,"from":Vector3.ZERO,"to":Vector3.ZERO})

func _throw(parade,c: Dictionary,id: int,when: float,page: int) -> void:
	var side := 1.0 if page%2==0 else -1.0
	var route = parade.royal_route
	var at: float = parade.royal_at(when)+(5.85 if page<2 else -10.49)
	var p: Vector2 = route.point(at)
	var d: Vector2 = route.forward(at)
	var start := p+d.orthogonal()*side*1.99+d*0.29
	var end := p+d.orthogonal()*side*(2.45+0.215*sin(id*8.9))+d*(1.72+0.634*cos(id*1.29))
	c.from = Vector3(start.x,MapData.foot(start)+1.23,start.y)
	c.to = Vector3(end.x,MapData.foot(end)+0.116,end.y)
	c.id = id
	c.taken = false

func _distribute(parade,seconds: float,dt: float,nearby: bool) -> void:
	for i in 4:
		var n = pages[i]
		var side := 1.0 if i%2==0 else -1.0
		var at: float = parade.royal_s+(5.85 if i<2 else -10.49)
		var d: Vector2 = parade.royal_route.forward(at)
		var p: Vector2 = parade.royal_route.point(at)+d.orthogonal()*side*1.31
		n.position = Vector3(p.x,MapData.foot(p),p.y)
		n.rotation.y = atan2(d.x,d.y)+side*0.51
		n.anim(parade.rest<0 and parade.G.clock<parade.ROYAL_ARRIVAL,dt,3.8)
		var turn := seconds/PERIOD-i*0.25
		var toss := floori(turn)
		var age := (turn-toss)*PERIOD
		var arm := smoothstep(0.0,0.44,minf(age,PERIOD-age))
		var hand := Vector3(side*0.49,1.239,0.566).lerp(Vector3(-side*0.11,0.85,0.493),arm)
		var grip := Vector3(-side*0.49,0.739,0.44)
		n.box_hands(grip if side>0 else hand,hand if side>0 else grip)
		n.neck.rotation.y = side*(0.29+0.313*sin(seconds*2.7+i))
		for j in COUNT:
			var k := toss-j
			var c: Dictionary = sweets[posmod(k,COUNT)*4+i]
			var model: Node3D = c.model
			if k<0 or not nearby:
				model.hide()
				continue
			var id := 4*k+i
			var elapsed := age+j*PERIOD
			if c.id!=id: _throw(parade,c,id,seconds-elapsed,i)
			model.visible = not c.taken
			if c.taken: continue
			var u := minf(elapsed/FLIGHT,1.0)
			c.landed = u>=1.0
			var hop := sin(PI*clampf((elapsed-FLIGHT)*4,0,1))*0.163
			model.position = (c.from as Vector3).lerp(c.to,u)+Vector3.UP*(4.4*u*(1-u)+hop)
			model.rotation = Vector3(u*TAU,id*2.35,u*TAU)
			model.scale = Vector3.ONE*(1.0-smoothstep(COUNT*PERIOD-0.53,COUNT*PERIOD,elapsed))

func nearest(p: Vector2) -> Dictionary:
	var pick := {}
	var best := 1.55*1.55
	for c in sweets:
		if not c.model.visible or not c.landed or c.taken: continue
		var dist := p.distance_squared_to(Vector2(c.to.x,c.to.z))
		if dist<best:
			best = dist
			pick = c
	return pick

func quiet() -> void:
	song.stop()
	callout.hide()
	spoken = -1
	for c in sweets: c.model.hide()

func perform(parade,seconds: float,night: float,dt: float,gap: float,free: bool) -> void:
	place(parade.royal_route,parade.royal_s,night)
	_mats[GOLD].emission_energy_multiplier = 0.06+0.52*night
	_distribute(parade,seconds,dt,gap<60)
	var line := floori(seconds/31.0)%3
	var age := fposmod(seconds,31.0)-7.0
	if parade.rest>=0:
		line = parade.stop_index
		age = parade.rest-0.61
	var greeting: bool = free and gap<15 and age>=0 and age<3.51
	for i in 3:
		var n = kings[i]
		var side := -1.0 if i==1 else 1.0
		var beat := seconds*(3.28+0.28*i)+2.17*i
		var wave := 1.0 if greeting and line==i else smoothstep(-0.75,0.45,sin(beat*0.297))
		n.idle_tick(dt)
		n.neck.rotation.y = 0.28*sin(beat*0.47)+side*0.08
		n.neck.rotation.x = 0.07+0.059*cos(beat)
		var hand := Vector3(side*(0.6+0.151*sin(beat*1.96)),1.29+0.106*cos(beat),0.289)
		var lap := Vector3(side*0.447,0.728,0.35)
		var still := Vector3(-side*0.446,0.721,0.357)
		n.box_hands(still if side>0 else lap.lerp(hand,wave),lap.lerp(hand,wave) if side>0 else still)
	callout.hide()
	if greeting:
		var camera := get_viewport().get_camera_3d()
		var anchor: Vector3 = kings[line].global_position+Vector3.UP*(2.47 if line==0 else 3.73)
		if camera and not camera.is_position_behind(anchor) and camera.global_position.distance_squared_to(anchor)<19*19:
			var frame := get_viewport().get_visible_rect().size
			callout.text = Loc.t("na_noel_wave")[line] if noel else Loc.t("na_royal"+str(line))
			callout.follow(camera,anchor,Rect2(frame*Vector2(0.04,0.205),frame*Vector2(0.92,0.67)),25.0)
		var syllable := floori(age*7.0)
		if dt>0 and syllable!=spoken and syllable<17:
			Sfx.voice("aeioeoa"[syllable%7],"adult_m",0.821+0.14*line)
		spoken = syllable
	else: spoken = -1
